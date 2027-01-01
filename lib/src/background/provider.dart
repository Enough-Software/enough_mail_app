import 'dart:convert';
import 'dart:math';

import 'package:background_fetch/background_fetch.dart';
import 'package:enough_mail/enough_mail.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../account/provider.dart';
import '../account/storage.dart';
import '../app_lifecycle/provider.dart';
import '../logger.dart';
import '../mail/provider.dart';
import '../mail/service.dart';
import '../notification/provider.dart';
import '../notification/service.dart';
import 'model.dart';

part 'provider.g.dart';

/// Registers the background service to check for emails regularly
@Riverpod(keepAlive: true)
class Background extends _$Background {
  @override
  Future<void> build() {
    if (!_isSupported) {
      return Future.value();
    }
    final isInactive = ref.watch(appIsInactivatedProvider);
    if (isInactive) {
      return _saveStateOnPause();
    }

    return Future.value();
  }

  /// Is the background provider supported on the current platform?
  static bool get _isSupported =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Configures and registers the background service
  Future<void> init() async {
    if (!_isSupported) {
      return;
    }
    await BackgroundFetch.configure(
      BackgroundFetchConfig(
        minimumFetchInterval: 15,
        startOnBoot: true,
        stopOnTerminate: false,
        enableHeadless: true,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresStorageNotLow: false,
        requiresDeviceIdle: false,
        requiredNetworkType: NetworkType.ANY,
      ),
      (String taskId) => _runFetch(
        taskId,
        notificationService: ref.read(notificationServiceProvider),
      ),
      _timeOutFetch,
    );
    if (defaultTargetPlatform == TargetPlatform.android) {
      final registered = await BackgroundFetch.registerHeadlessTask(
        backgroundFetchHeadlessTask,
      );
      if (!registered) {
        logger.w('Unable to register Android headless background fetch');
      }
    }
  }

  Future<void> _saveStateOnPause() async {
    final accounts = ref.read(realAccountsProvider);
    final mailClients = accounts
        .map((account) => ref.read(mailClientSourceProvider(account: account)))
        .toList();
    final futures = <Future>[];
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final jsonText = preferences.getString(_keyInboxUids);
    final info = BackgroundUpdateInfo.fromJsonText(jsonText);
    for (final client in mailClients) {
      futures.add(_addNextUidFor(client, info));
    }
    await Future.wait(futures);
    logger.d('Updated UIDs, new UIDs found: ${info.containsUpdatedEntries}');
    if (info.containsUpdatedEntries) {
      final stringValue = jsonEncode(info.toJson());
      logger.d('nextUids: $stringValue');
      await preferences.setString(_keyInboxUids, stringValue);
    }
  }

  Future<void> _addNextUidFor(
    MailClient mailClient,
    BackgroundUpdateInfo info,
  ) async {
    try {
      var box = mailClient.selectedMailbox;
      if (box == null || !box.isInbox) {
        await mailClient.connect();
        box = await mailClient.selectInbox();
      }
      final uidNext = box.uidNext;
      if (uidNext != null) {
        info.updateForEmail(mailClient.account.email, uidNext);
      }
    } catch (e, s) {
      logger.e(
        'Error while getting Inbox.nextUids '
        'for ${mailClient.account.email}: $e',
        error: e,
        stackTrace: s,
      );
    }
  }
}

const String _keyInboxUids = 'nextUidsInfo';

/// Fetches mail on Android when the app is not running.
@pragma('vm:entry-point')
Future<void> backgroundFetchHeadlessTask(HeadlessEvent event) =>
    event.timeout ? _timeOutFetch(event.taskId) : _runFetch(event.taskId);

final _activeFetches = <String, _FetchRun>{};

class _FetchRun {
  _FetchRun(this.taskId);

  final String taskId;
  bool timedOut = false;
  Future<void>? _completion;

  Future<void> finish() => _completion ??= BackgroundFetch.finish(taskId);
}

Future<void> _timeOutFetch(String taskId) {
  logger.w('Background fetch timed out: $taskId');
  final run = _activeFetches[taskId];
  if (run == null) {
    return BackgroundFetch.finish(taskId);
  }
  run.timedOut = true;

  return run.finish();
}

Future<void> _runFetch(
  String taskId, {
  NotificationService? notificationService,
}) async {
  if (_activeFetches.containsKey(taskId)) return;
  final run = _activeFetches[taskId] = _FetchRun(taskId);
  logger.d('Running background fetch $taskId');
  try {
    await _checkForNewMail(run, notificationService: notificationService);
  } catch (e, s) {
    logger.e('Unable to check for new mail: $e', error: e, stackTrace: s);
  } finally {
    try {
      await run.finish();
    } finally {
      _activeFetches.remove(taskId);
    }
  }
}

Future<void> _checkForNewMail(
  _FetchRun run, {
  NotificationService? notificationService,
}) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.reload();
  if (run.timedOut) return;

  final inboxUidsText = preferences.getString(_keyInboxUids);
  if (inboxUidsText == null || inboxUidsText.isEmpty) {
    logger.w('WARNING: no previous UID infos found, exiting.');

    return;
  }

  final info = BackgroundUpdateInfo.fromJsonText(inboxUidsText);
  const storage = AccountStorage();
  final accounts = await storage.loadAccounts();
  if (run.timedOut || accounts.isEmpty) return;
  final mailClients = accounts.map(
    (account) => EmailService.instance.createMailClient(
      account.mailAccount,
      account.name,
      null,
    ),
  );
  final usedNotificationService =
      notificationService ?? NotificationService.instance;
  if (notificationService == null) {
    await usedNotificationService.init(checkForLaunchDetails: false);
    if (run.timedOut) return;
  }
  final futures = <Future>[];
  for (final mailClient in mailClients) {
    final previousUidNext =
        info.nextExpectedUidForEmail(mailClient.account.email) ?? 0;
    futures.add(
      _loadNewMessage(
        mailClient,
        previousUidNext,
        usedNotificationService,
        info,
        run,
      ),
    );
  }
  await Future.wait(futures);
  if (!run.timedOut && info.containsUpdatedEntries) {
    final serialized = jsonEncode(info.toJson());
    await preferences.setString(_keyInboxUids, serialized);
  }
}

Future<void> _loadNewMessage(
  MailClient mailClient,
  int previousUidNext,
  NotificationService notificationService,
  BackgroundUpdateInfo info,
  _FetchRun run,
) async {
  if (run.timedOut) return;
  try {
    try {
      await mailClient.connect();
      if (run.timedOut) return;
      final inbox = await mailClient.selectInbox();
      final uidNext = inbox.uidNext;
      if (run.timedOut || uidNext == null || uidNext == previousUidNext) return;

      final sequence = MessageSequence.fromRangeToLast(
        // Limit the initial fetch when this account has no UID baseline.
        previousUidNext == 0 ? max(1, uidNext - 10) : previousUidNext,
        isUidSequence: true,
      );
      final mimeMessages = await mailClient.fetchMessageSequence(
        sequence,
        fetchPreference: FetchPreference.envelope,
      );
      for (final mimeMessage in mimeMessages) {
        if (run.timedOut) return;
        if (!mimeMessage.isSeen) {
          await notificationService.sendLocalNotificationForMail(
            mimeMessage,
            mailClient.account.email,
          );
        }
      }
      if (!run.timedOut) {
        info.updateForEmail(mailClient.account.email, uidNext);
      }
    } finally {
      await mailClient.disconnect();
    }
  } catch (e, s) {
    logger.e(
      'Unable to process background operation '
      'for ${mailClient.account.name}: $e',
      error: e,
      stackTrace: s,
    );
  }
}

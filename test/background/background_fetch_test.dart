import 'dart:async';

import 'package:background_fetch/background_fetch.dart';
import 'package:enough_mail_app/src/background/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _methods = MethodChannel(
  'com.transistorsoft/flutter_background_fetch/methods',
);
const _events = MethodChannel(
  'com.transistorsoft/flutter_background_fetch/events',
);
const _storage = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    for (final channel in [_methods, _events, _storage]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
  });

  test(
    'scheduled iOS fetch checks mail and finishes only once on timeout',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      SharedPreferences.setMockInitialValues({
        'firstRun': false,
        'nextUidsInfo': '{"uidsByEmail":"{}"}',
      });
      final reads = <String>[];
      final pendingRead = Completer<String>();
      final readStarted = Completer<void>();
      messenger.setMockMethodCallHandler(_storage, (call) async {
        expect(call.method, 'read');
        reads.add((call.arguments as Map)['key'] as String);
        if (reads.length == 1) return '[]';
        readStarted.complete();

        return pendingRead.future;
      });
      final finished = <String>[];
      final normalFinished = Completer<void>();
      final timeoutFinished = Completer<void>();
      messenger
        ..setMockMethodCallHandler(_events, (_) async => null)
        ..setMockMethodCallHandler(_methods, (call) async {
          if (call.method == 'configure') {
            return BackgroundFetch.STATUS_AVAILABLE;
          }
          expect(call.method, 'finish');
          final taskId = call.arguments as String;
          finished.add(taskId);
          if (taskId == 'normal') normalFinished.complete();
          if (taskId == 'slow') timeoutFinished.complete();

          return null;
        });
      final container = ProviderContainer.test();
      await container.read(backgroundProvider.notifier).init();

      Future<void> sendEvent(String taskId, {required bool timeout}) =>
          messenger.handlePlatformMessage(
            _events.name,
            _events.codec.encodeSuccessEnvelope({
              'taskId': taskId,
              'timeout': timeout,
            }),
            null,
          );

      await sendEvent('normal', timeout: false);
      await normalFinished.future;
      expect(reads, ['accts']);

      await sendEvent('slow', timeout: false);
      await readStarted.future;
      await sendEvent('slow', timeout: true);
      await timeoutFinished.future;
      expect(pendingRead.isCompleted, isFalse);
      pendingRead.complete('[]');
      await Future<void>.delayed(Duration.zero);
      expect(finished, ['normal', 'slow']);
    },
  );

  test('Android headless timeout tells the plugin to finish', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(_methods, (call) async {
      calls.add(call);

      return null;
    });

    await backgroundFetchHeadlessTask(HeadlessEvent('headless', true));
    expect(calls.single.method, 'finish');
    expect(calls.single.arguments, 'headless');
  });
}

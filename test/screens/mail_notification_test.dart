import 'dart:convert';

import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/app.dart';
import 'package:enough_mail_app/src/background/provider.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
import 'package:enough_mail_app/src/mail/provider.dart';
import 'package:enough_mail_app/src/models/async_mime_source.dart';
import 'package:enough_mail_app/src/notification/model.dart';
import 'package:enough_mail_app/src/routes/provider.dart';
import 'package:enough_mail_app/src/screens/base.dart';
import 'package:enough_mail_app/src/screens/message_details_screen.dart';
import 'package:enough_mail_app/src/widgets/app_drawer.dart';
import 'package:enough_mail_flutter/enough_mail_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _text = AppLocalizationsEn();
const _subject = 'Photo from the trip';
const _sender = 'Trip photographer';
const _notifications = MethodChannel(
  'dexterous.com/flutter/local_notifications',
);

void main() {
  setUpAll(() {
    registerFallbackValue(MimeMessage());
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  });

  testWidgets('a notification cold-launch opens mail above the Unified Inbox', (
    tester,
  ) async {
    await _startApp(tester, launchedByNotification: true);

    _expectNotifiedMessage(tester);
    await _goBack(tester);
    expect(find.byType(MessageDetailsScreen), findsNothing);
    expect(_title(tester), _text.unifiedFolderInbox);
  });

  testWidgets('a notification tap on resume preserves the previous mailbox', (
    tester,
  ) async {
    final response = await _startApp(tester, launchedByNotification: false);
    expect(_title(tester), _text.unifiedFolderInbox);

    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppDrawer),
        matching: find.text(_text.unifiedFolderSent),
      ),
    );
    await tester.pumpAndSettle();
    expect(_title(tester), _text.unifiedFolderSent);

    final binding = tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final messenger = binding.defaultBinaryMessenger;
    await messenger.handlePlatformMessage(
      _notifications.name,
      _notifications.codec.encodeMethodCall(
        MethodCall('didReceiveNotificationResponse', response),
      ),
      null,
    );
    await tester.pumpAndSettle();

    _expectNotifiedMessage(tester);
    await _goBack(tester);
    expect(find.byType(MessageDetailsScreen), findsNothing);
    expect(_title(tester), _text.unifiedFolderSent);
    await _goBack(tester);
    expect(_title(tester), _text.unifiedFolderInbox);
  });
}

Future<Map<String, Object>> _startApp(
  WidgetTester tester, {
  required bool launchedByNotification,
}) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final messenger = tester.binding.defaultBinaryMessenger;
  addTearDown(() {
    messenger.setMockMethodCallHandler(_notifications, null);
    _notifications.setMethodCallHandler(null);
  });

  final first = _account('first');
  final second = _account('second');
  // An image-only message exercises the body renderer without a native WebView.
  final message =
      MimeMessage.parseFromText(
          'From: $_sender <sender@example.com>\r\n'
          'To: ${second.email}\r\n'
          'Subject: $_subject\r\n'
          'Date: Mon, 1 Jun 2026 10:00:00 +0000\r\n'
          'Content-Type: image/png\r\n'
          'Content-Transfer-Encoding: base64\r\n\r\n'
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8'
          '/x8AAwMCAO+ip1sAAAAASUVORK5CYII=\r\n',
        )
        ..uid = 42
        ..sequenceId = 7
        ..guid = 123
        ..flags = [MessageFlags.seen];
  final payload = MailNotificationPayload.fromMail(message, second.email);
  final response = <String, Object>{
    'notificationId': payload.guid,
    'notificationResponseType':
        NotificationResponseType.selectedNotification.index,
    'payload': 'msg:${jsonEncode(payload.toJson())}',
  };
  messenger.setMockMethodCallHandler(
    _notifications,
    (call) async => switch (call.method) {
      'initialize' => true,
      'getNotificationAppLaunchDetails' => {
        'notificationLaunchedApp': launchedByNotification,
        if (launchedByNotification) 'notificationResponse': response,
      },
      'cancel' => null,
      _ => throw MissingPluginException(call.method),
    },
  );

  final router = standardRouterConfig;
  addTearDown(router.dispose);
  final container = ProviderContainer.test(
    overrides: [
      routerConfigProvider.overrideWithValue(router),
      realAccountsProvider.overrideWith(() => _Accounts([first, second])),
      backgroundProvider.overrideWith(_NoBackgroundFetch.new),
      realMimeSourceProvider.overrideWith2(
        (_) => _InMemoryMimeSource(second, message),
      ),
    ],
  );
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const EnoughMailApp(appName: 'Maily'),
    ),
  );
  await tester.pumpAndSettle();

  return response;
}

void _expectNotifiedMessage(WidgetTester tester) {
  expect(find.byType(MessageDetailsScreen), findsOneWidget);
  expect(_title(tester), _subject);
  expect(find.text(_sender), findsOneWidget);
  expect(
    find.descendant(
      of: find.byType(MimeMessageViewer),
      matching: find.byType(Image),
    ),
    findsOneWidget,
  );
}

String _title(WidgetTester tester) =>
    tester.widget<BaseTitle>(find.byType(BaseTitle)).title;

Future<void> _goBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

RealAccount _account(String name) => RealAccount(
  MailAccount.fromManualSettings(
    name: name,
    email: '$name@example.com',
    incomingHost: 'imap.example.com',
    outgoingHost: 'smtp.example.com',
    password: 'test-password',
  ),
);

class _Accounts extends RealAccounts {
  _Accounts(this.accounts);

  final List<RealAccount> accounts;

  @override
  Future<void> init() async => state = accounts;
}

class _NoBackgroundFetch extends Background {
  @override
  Future<void> build() async {}

  @override
  Future<void> init() async {}
}

class _InMemoryMimeSource extends RealMimeSource {
  _InMemoryMimeSource(this.notifiedAccount, this.message);

  final RealAccount notifiedAccount;
  final MimeMessage message;

  @override
  Future<AsyncMimeSource> build({
    required RealAccount account,
    Mailbox? mailbox,
  }) async {
    final inbox = Mailbox.virtual('INBOX', [MailboxFlag.inbox]);
    final sent = Mailbox.virtual('Sent', [MailboxFlag.sent]);
    final tree = Tree<Mailbox?>(null)
      ..populateFromList([inbox, sent], (child) => null);
    final client = _MailClient();
    when(() => client.account).thenReturn(account.mailAccount);
    when(() => client.listMailboxesAsTree(createIntermediate: false))
        .thenAnswer((_) async => tree);
    if (account == notifiedAccount && mailbox == null) {
      when(
        () => client.fetchMessageContents(
          any(
            that: isA<MimeMessage>()
                .having((mime) => mime.uid, 'UID', message.uid)
                .having(
                  (mime) => mime.sequenceId,
                  'sequence ID',
                  message.sequenceId,
                ),
          ),
        ),
      ).thenAnswer((_) async => message);
    }

    final source = _EmptyMimeSource();
    when(() => source.mailClient).thenReturn(client);
    when(() => source.mailbox).thenReturn(mailbox ?? inbox);
    when(() => source.isSent).thenReturn(mailbox?.isSent ?? false);
    when(() => source.supportsSearching).thenReturn(false);
    when(() => source.supportsDeleteAll).thenReturn(false);
    when(() => source.supportsMessageFolders).thenReturn(false);
    when(() => source.size).thenReturn(0);
    when(source.init).thenAnswer((_) async {});

    return source;
  }
}

class _MailClient extends Mock implements MailClient {}

class _EmptyMimeSource extends Mock implements AsyncMimeSource {}

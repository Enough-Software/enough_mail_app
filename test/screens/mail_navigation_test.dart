import 'dart:async';

import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/contact/model.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
import 'package:enough_mail_app/src/mail/provider.dart';
import 'package:enough_mail_app/src/models/async_mime_source.dart';
import 'package:enough_mail_app/src/models/compose_data.dart';
import 'package:enough_mail_app/src/routes/provider.dart';
import 'package:enough_mail_app/src/routes/routes.dart';
import 'package:enough_mail_app/src/scaffold_messenger/service.dart';
import 'package:enough_mail_app/src/screens/base.dart';
import 'package:enough_mail_app/src/screens/compose_screen.dart';
import 'package:enough_mail_app/src/widgets/app_drawer.dart';
import 'package:enough_mail_app/src/widgets/recipient_input_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

final _text = AppLocalizationsEn();
const _firstAccountName = 'First account';
const _firstAccountEmail = 'first@example.com';
const _recipient = 'recipient@example.com';
const _subject = 'Meeting notes';
const _body = 'Here are the notes from today.';

void main() {
  setUpAll(() => registerFallbackValue(MimeMessage()));

  testWidgets('back from unified Sent returns to the Unified Inbox', (
    tester,
  ) async {
    await _startInUnifiedInbox(tester);

    await _openDrawer(tester);
    await _tapDrawerEntry(tester, _text.unifiedFolderSent);
    _expectMailbox(tester, _text.unifiedFolderSent);

    await _goBack(tester);
    _expectMailbox(tester, _text.unifiedFolderInbox);
  });

  testWidgets(
    'back from the first account Inbox returns to the Unified Inbox',
    (tester) async {
      await _startInUnifiedInbox(tester);

      await _selectFirstAccount(tester);
      _expectMailbox(
        tester,
        _text.folderInbox,
        accountEmail: _firstAccountEmail,
      );

      await _goBack(tester);
      _expectMailbox(tester, _text.unifiedFolderInbox);
    },
  );

  testWidgets(
    'back from account Sent returns to account Inbox, then Unified Inbox',
    (tester) async {
      await _startInUnifiedInbox(tester);

      await _selectFirstAccount(tester);
      _expectMailbox(
        tester,
        _text.folderInbox,
        accountEmail: _firstAccountEmail,
      );
      await _openDrawer(tester);
      await _tapDrawerEntry(tester, _text.folderSent);
      _expectMailbox(
        tester,
        _text.folderSent,
        accountEmail: _firstAccountEmail,
      );

      await _goBack(tester);
      _expectMailbox(
        tester,
        _text.folderInbox,
        accountEmail: _firstAccountEmail,
      );
      await _goBack(tester);
      _expectMailbox(tester, _text.unifiedFolderInbox);
    },
  );

  testWidgets(
    'sending closes the editor and shows only the success message',
    (tester) async {
      final delivery = Completer<void>();
      final sent = <MimeMessage>[];
      await _startInUnifiedInbox(
        tester,
        send: (message) {
          sent.add(message);
          return delivery.future;
        },
      );
      await _writeEmail(tester);

      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text(_text.composeLeftByMistake), findsNothing);
      expect(find.text(_text.composeMailSendSuccess), findsNothing);
      final message = sent.single;
      expect(message.to!.single.email, _recipient);
      expect(message.decodeSubject(), _subject);
      expect(message.decodeTextPlainPart()?.trim(), _body);

      delivery.complete();
      await tester.pumpAndSettle();

      expect(find.byType(ComposeScreen), findsNothing);
      _expectMailbox(tester, _text.unifiedFolderInbox);
      expect(find.text(_text.composeMailSendSuccess), findsOneWidget);
      expect(find.text(_text.composeLeftByMistake), findsNothing);
    },
  );

  testWidgets('back from an unsent email still offers to resume editing', (
    tester,
  ) async {
    final sent = <MimeMessage>[];
    await _startInUnifiedInbox(
      tester,
      send: (message) async => sent.add(message),
    );
    await _writeEmail(tester);

    await _goBack(tester);

    expect(find.byType(ComposeScreen), findsNothing);
    _expectMailbox(tester, _text.unifiedFolderInbox);
    expect(find.text(_text.composeLeftByMistake), findsOneWidget);
    expect(
      find.widgetWithText(SnackBarAction, _text.actionUndo),
      findsOneWidget,
    );
    expect(find.text(_text.composeMailSendSuccess), findsNothing);
    expect(sent, isEmpty);
  });
}

Future<void> _startInUnifiedInbox(
  WidgetTester tester, {
  Future<void> Function(MimeMessage)? send,
}) async {
  final firstAccount = _account(_firstAccountName, _firstAccountEmail);
  final accounts = [
    firstAccount,
    _account('Second account', 'second@example.com'),
  ];
  final sender = _MailClient();
  if (send != null) {
    when(() => sender.account).thenReturn(firstAccount.mailAccount);
    when(() => sender.sendMessage(any(), from: firstAccount.fromAddress))
        .thenAnswer(
          (invocation) =>
              send(invocation.positionalArguments.single as MimeMessage),
        );
  }
  final router = standardRouterConfig..goNamed(Routes.mail);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        realAccountsProvider.overrideWith(
          () => _ConfiguredAccounts(accounts),
        ),
        realMimeSourceProvider.overrideWith2((_) => _InMemoryMimeSource()),
        if (send != null)
          mailClientSourceProvider(account: firstAccount)
              .overrideWithValue(sender),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        scaffoldMessengerKey:
            ScaffoldMessengerService.instance.scaffoldMessengerKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  _expectMailbox(tester, _text.unifiedFolderInbox);
}

Future<void> _writeEmail(WidgetTester tester) async {
  final router = GoRouter.of(tester.element(find.byType(BaseTitle)));
  // Use the real route in plain-text mode to avoid a native WebView.
  unawaited(
    router.pushNamed<void>(
      Routes.mailCompose,
      extra: ComposeData(
        null,
        MessageBuilder(),
        ComposeAction.newMessage,
        composeMode: ComposeMode.plainText,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(ComposeScreen), findsOneWidget);

  final recipientField = find.descendant(
    of: find.byType(RecipientInputField),
    matching: find.byType(EditableText),
  );
  await tester.enterText(recipientField, _recipient);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == _text.composeSubjectLabel,
    ),
    _subject,
  );
  await tester.enterText(
    find.byWidgetPredicate(
      (widget) => widget is TextField && widget.minLines == 10,
    ),
    _body,
  );
  await tester.pumpAndSettle();
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byType(DrawerButton));
  await tester.pumpAndSettle();
}

Future<void> _tapDrawerEntry(WidgetTester tester, String label) async {
  final entry = find.descendant(
    of: find.byType(AppDrawer),
    matching: find.text(label),
  );
  await tester.ensureVisible(entry);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> _selectFirstAccount(WidgetTester tester) async {
  await _openDrawer(tester);
  await _tapDrawerEntry(tester, _text.drawerAccountsSectionTitle(3));
  await _tapDrawerEntry(tester, _firstAccountName);
}

Future<void> _goBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void _expectMailbox(
  WidgetTester tester,
  String title, {
  String? accountEmail,
}) {
  final appBarTitle = tester.widget<BaseTitle>(find.byType(BaseTitle));
  expect(appBarTitle.title, title);
  if (accountEmail != null) {
    expect(appBarTitle.subtitle, accountEmail);
  }
}

RealAccount _account(String name, String email) => RealAccount(
  MailAccount.fromManualSettings(
    name: name,
    email: email,
    incomingHost: 'imap.example.com',
    outgoingHost: 'smtp.example.com',
    password: 'test-password',
  ),
  contactManager: ContactManager([]),
);

class _ConfiguredAccounts extends RealAccounts {
  _ConfiguredAccounts(this.accounts);

  final List<RealAccount> accounts;

  @override
  List<RealAccount> build() => accounts;
}

class _InMemoryMimeSource extends RealMimeSource {
  @override
  Future<AsyncMimeSource> build({
    required RealAccount account,
    Mailbox? mailbox,
  }) async {
    final inbox = Mailbox(
      encodedName: 'INBOX',
      encodedPath: 'INBOX',
      flags: [MailboxFlag.inbox],
      pathSeparator: '/',
    );
    final sent = Mailbox(
      encodedName: 'Sent',
      encodedPath: 'Sent',
      flags: [MailboxFlag.sent],
      pathSeparator: '/',
    );
    final tree = Tree<Mailbox?>(null)
      ..populateFromList([inbox, sent], (child) => null);
    final client = _MailClient();
    when(() => client.account).thenReturn(account.mailAccount);
    when(() => client.listMailboxesAsTree(createIntermediate: false))
        .thenAnswer((_) async => tree);

    final source = _EmptyMimeSource();
    when(() => source.mailClient).thenReturn(client);
    when(() => source.mailbox).thenReturn(mailbox ?? inbox);
    when(() => source.isSent).thenReturn(mailbox?.isSent ?? false);
    when(() => source.supportsSearching).thenReturn(false);
    when(() => source.supportsDeleteAll).thenReturn(false);
    when(() => source.size).thenReturn(0);
    when(source.init).thenAnswer((_) async {});

    return source;
  }
}

class _MailClient extends Mock implements MailClient {}

class _EmptyMimeSource extends Mock implements AsyncMimeSource {}

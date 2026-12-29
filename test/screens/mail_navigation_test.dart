import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
import 'package:enough_mail_app/src/mail/provider.dart';
import 'package:enough_mail_app/src/models/async_mime_source.dart';
import 'package:enough_mail_app/src/routes/provider.dart';
import 'package:enough_mail_app/src/routes/routes.dart';
import 'package:enough_mail_app/src/screens/base.dart';
import 'package:enough_mail_app/src/widgets/app_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

final _text = AppLocalizationsEn();
const _firstAccountName = 'First account';
const _firstAccountEmail = 'first@example.com';

void main() {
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
}

Future<void> _startInUnifiedInbox(WidgetTester tester) async {
  final accounts = [
    _account(_firstAccountName, _firstAccountEmail),
    _account('Second account', 'second@example.com'),
  ];
  final router = standardRouterConfig..goNamed(Routes.mail);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        realAccountsProvider.overrideWith(
          () => _ConfiguredAccounts(accounts),
        ),
        realMimeSourceProvider.overrideWith2((_) => _InMemoryMimeSource()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  _expectMailbox(tester, _text.unifiedFolderInbox);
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

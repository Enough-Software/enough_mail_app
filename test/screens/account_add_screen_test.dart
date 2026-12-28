import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/hoster/service.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
import 'package:enough_mail_app/src/mail/provider.dart';
import 'package:enough_mail_app/src/routes/provider.dart';
import 'package:enough_mail_app/src/routes/routes.dart';
import 'package:enough_mail_app/src/screens/account_add_screen.dart';
import 'package:enough_mail_app/src/screens/account_server_details_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

const _email = 'test@enough.de';
const _password = 'secret';
const _incoming = 'imap.enough.de';
const _outgoing = 'smpt.enough.de';
const _incomingPort = 993;
const _outgoingPort = 465;
const _providerName = 'Enough Mail';
const _userName = 'Test User';
final _text = AppLocalizationsEn();
const _mailboxKey = Key('new-account-mailbox');

void main() {
  testWidgets('creates an account using automatically discovered settings', (
    tester,
  ) async {
    final harness = await _start(tester, _discoveredHoster());

    expect(
      find.text(_text.addAccountResolvedSettingsWrongAction(_providerName)),
      findsOneWidget,
    );
    await _enter(tester, _text.addAccountPasswordLabel, _password);
    await _continue(tester);

    await _finish(tester, harness);
  });

  testWidgets('creates an account manually after discovery fails', (
    tester,
  ) async {
    final harness = await _start(tester, null);

    expect(
      find.text(_text.addAccountResolvingSettingsFailedInfo(_email)),
      findsOneWidget,
    );
    await _openManualSettings(tester, _text.addAccountEditManuallyAction);
    await _enterManualSettings(tester, _incoming, _outgoing);

    await _finish(tester, harness);
  });

  testWidgets('continues custom setup using the production routes', (
    tester,
  ) async {
    final harness = await _start(
      tester,
      _discoveredHoster(),
      appRouter: standardRouterConfig..goNamed(Routes.accountAdd),
    );
    await _openManualSettings(
      tester,
      _text.addAccountResolvedSettingsWrongAction(_providerName),
    );
    await _enterManualSettings(tester, _incoming, _outgoing);

    expect(find.byType(AccountServerDetailsScreen), findsNothing);
    expect(
      find.text(_text.addAccountVerifyingSuccessInfo(_email)),
      findsOneWidget,
    );
    _expectSettings(harness.verificationAttempts.single, _incoming, _outgoing);
  });

  testWidgets('dismissing the provider picker stays on account setup', (
    tester,
  ) async {
    await _start(tester, _discoveredHoster());
    final switchProvider = find.text(
      _text.addAccountResolvedSettingsWrongAction(_providerName),
    );
    await _tap(tester, switchProvider);
    expect(find.text(_text.accountProviderCustom), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AccountServerDetailsScreen), findsNothing);
    expect(switchProvider.hitTestable(), findsOneWidget);
  });

  testWidgets('creates an account with settings that override discovery', (
    tester,
  ) async {
    final harness = await _start(tester, _discoveredHoster());
    const manualIncoming = 'manual-imap.enough.de';
    const manualOutgoing = 'manual-smpt.enough.de';

    await _openManualSettings(
      tester,
      _text.addAccountResolvedSettingsWrongAction(_providerName),
    );
    await _enterManualSettings(tester, manualIncoming, manualOutgoing);

    await _finish(
      tester,
      harness,
      incoming: manualIncoming,
      outgoing: manualOutgoing,
    );
  });
}

MailHoster _discoveredHoster() => MailHoster(
  'enough.de',
  _incoming,
  ClientConfig()
    ..emailProviders = [
      ConfigEmailProvider(
        displayName: _providerName,
        displayShortName: _providerName,
        incomingServers: [
          const ServerConfig(
            type: ServerType.imap,
            hostname: _incoming,
            port: _incomingPort,
            socketType: SocketType.ssl,
            authentication: Authentication.plain,
            usernameType: UsernameType.emailAddress,
          ),
        ],
        outgoingServers: [
          const ServerConfig(
            type: ServerType.smtp,
            hostname: _outgoing,
            port: _outgoingPort,
            socketType: SocketType.ssl,
            authentication: Authentication.plain,
            usernameType: UsernameType.emailAddress,
          ),
        ],
      ),
    ],
);

class _InMemoryAccounts extends RealAccounts {
  @override
  void addAccount(RealAccount account) => state = [...state, account];
}

class _MailClient extends Mock implements MailClient {
  @override
  bool get isConnected => true;
}

typedef _Harness = ({
  List<MailAccount> verificationAttempts,
  ProviderContainer container,
});

Future<_Harness> _start(
  WidgetTester tester,
  MailHoster? discoveryResult, {
  GoRouter? appRouter,
}) async {
  final discoveryRequests = <String>[];
  final verificationAttempts = <MailAccount>[];
  final container = ProviderContainer.test(
    overrides: [
      mailHosterDiscoveryProvider.overrideWithValue((email) async {
        discoveryRequests.add(email);
        return discoveryResult;
      }),
      realAccountsProvider.overrideWith(_InMemoryAccounts.new),
      firstTimeMailClientSourceProvider.overrideWith((ref, args) async {
        final account = args.account.mailAccount;
        verificationAttempts.add(account);
        return ConnectedAccount(account, _MailClient());
      }),
    ],
  );
  final router =
      appRouter ??
      GoRouter(
        initialLocation: '/add',
        routes: [
          GoRoute(
            path: '/add',
            builder: (context, state) => const AccountAddScreen(),
          ),
          GoRoute(
            path: '/server-details',
            name: Routes.accountAddServerDetails,
            builder: (context, state) => AccountServerDetailsScreen(
              account: state.extra! as RealAccount,
            ),
          ),
          GoRoute(
            path: '/mail/:${Routes.pathParameterEmail}',
            name: Routes.mailForAccount,
            builder: (context, state) => Scaffold(
              key: _mailboxKey,
              body: Text(state.pathParameters[Routes.pathParameterEmail]!),
            ),
          ),
        ],
      );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _enter(tester, _text.addAccountEmailLabel, _email);
  await _continue(tester);

  expect(discoveryRequests, [_email]);
  return (verificationAttempts: verificationAttempts, container: container);
}

Future<void> _openManualSettings(WidgetTester tester, String action) async {
  await _tap(tester, find.text(action));
  await _tap(tester, find.text(_text.accountProviderCustom));
  expect(find.byType(AccountServerDetailsScreen), findsOneWidget);
  expect(
    tester
        .widget<TextField>(_field(_text.addAccountEmailLabel))
        .controller!
        .text,
    _email,
  );
}

Future<void> _enterManualSettings(
  WidgetTester tester,
  String incoming,
  String outgoing,
) async {
  await _enter(tester, _text.accountDetailsPasswordLabel, _password);
  await _enter(tester, _text.accountDetailsIncomingLabel, incoming);
  await _enter(tester, _text.accountDetailsOutgoingLabel, outgoing);
  await _tap(
    tester,
    find.text(_text.accountDetailsAdvancedIncomingSectionTitle),
  );
  await _enter(tester, _text.accountDetailsIncomingPortLabel, '$_incomingPort');
  await _tap(
    tester,
    find.text(_text.accountDetailsAdvancedOutgoingSectionTitle),
  );
  await _enter(tester, _text.accountDetailsOutgoingPortLabel, '$_outgoingPort');
  await _tap(tester, find.byIcon(Icons.save));
}

Future<void> _finish(
  WidgetTester tester,
  _Harness harness, {
  String incoming = _incoming,
  String outgoing = _outgoing,
}) async {
  expect(
    find.text(_text.addAccountVerifyingSuccessInfo(_email)),
    findsOneWidget,
  );
  expect(harness.container.read(realAccountsProvider), isEmpty);
  expect(harness.verificationAttempts, hasLength(1));
  _expectSettings(harness.verificationAttempts.single, incoming, outgoing);

  await _enter(tester, _text.addAccountNameOfUserLabel, _userName);
  await _continue(tester);

  final saved = harness.container.read(realAccountsProvider).single;
  _expectSettings(saved.mailAccount, incoming, outgoing);
  expect(saved.name, 'enough.de');
  expect(saved.userName, _userName);
  expect(
    find.descendant(of: find.byKey(_mailboxKey), matching: find.text(_email)),
    findsOneWidget,
  );
}

void _expectSettings(MailAccount account, String incoming, String outgoing) {
  expect(account.email, _email);
  _expectServer(account.incoming, ServerType.imap, incoming, _incomingPort);
  _expectServer(account.outgoing, ServerType.smtp, outgoing, _outgoingPort);
}

void _expectServer(
  MailServerConfig server,
  ServerType type,
  String host,
  int port,
) {
  final config = server.serverConfig;
  expect(config.type, type);
  expect(config.hostname, host);
  expect(config.port, port);
  expect(config.socketType, SocketType.ssl);
  expect(
    server.authentication,
    isA<PlainAuthentication>()
        .having((auth) => auth.userName, 'userName', _email)
        .having((auth) => auth.password, 'password', _password),
  );
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final finder = _field(label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> _continue(WidgetTester tester) =>
    _tap(tester, find.text('Continue').hitTestable());

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/app.dart';
import 'package:enough_mail_app/src/mail/provider.dart';
import 'package:enough_mail_app/src/routes/provider.dart';
import 'package:enough_mail_app/src/routes/routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final accountCount in [1, 2]) {
    final inboxName = accountCount == 1 ? 'Inbox' : 'Unified Inbox';
    testWidgets('foreground reconnects and downloads mail in $inboxName', (
      tester,
    ) async {
      final inboxes = List.generate(accountCount, _ImapInbox.new);
      await IOOverrides.runWithIOOverrides(() async {
        SharedPreferences.setMockInitialValues({});
        final accounts = inboxes.map((inbox) => inbox.account).toList();
        final router = standardRouterConfig..goNamed(Routes.mail);
        final container = ProviderContainer.test(
          overrides: [
            routerConfigProvider.overrideWithValue(router),
            realAccountsProvider.overrideWith(() => _Accounts(accounts)),
          ],
        );
        addTearDown(router.dispose);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EnoughMailApp(appName: 'Maily'),
          ),
        );
        final clients = accounts
            .map(
              (account) =>
                  container.read(mailClientSourceProvider(account: account)),
            )
            .toList();
        try {
          await tester.pumpAndSettle();
          for (final inbox in inboxes) {
            expect(inbox.connections, hasLength(1));
            expect(find.text(inbox.oldSubject), findsOneWidget);
          }

          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          await tester.pumpAndSettle();
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          // Advance close to, but not past, the client's five-minute IDLE poll.
          await tester.pump(const Duration(minutes: 4));
          for (final inbox in inboxes) {
            inbox.expireConnectionAndDeliverMail();
            expect(inbox.connections, hasLength(1));
            expect(find.text(inbox.newSubject), findsNothing);
          }

          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pump();
          // The expired socket never answers DONE, so IDLE times out.
          await tester.pump(const Duration(seconds: 6));
          await tester.pumpAndSettle();

          for (final inbox in inboxes) {
            expect(
              inbox.connections.skip(1).expand((socket) => socket.commands),
              contains(startsWith('UID FETCH ')),
            );
            expect(find.text(inbox.newSubject), findsOneWidget);
            expect(find.text(inbox.oldSubject), findsOneWidget);
          }
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await Future.wait(clients.map((client) => client.disconnect()));
          for (final inbox in inboxes) {
            for (final socket in inbox.connections) {
              await socket.close();
            }
          }
          // Let any superseded reconnect attempts finish unwinding.
          await tester.pump(const Duration(seconds: 25));
        }
      }, _ImapNetwork(inboxes));
    });
  }
}

class _Accounts extends RealAccounts {
  _Accounts(this.accounts);

  final List<RealAccount> accounts;

  @override
  List<RealAccount> build() => accounts;
}

final class _ImapNetwork extends IOOverrides {
  _ImapNetwork(this.inboxes);

  final List<_ImapInbox> inboxes;

  @override
  Future<Socket> socketConnect(
    Object? host,
    int port, {
    Object? sourceAddress,
    int sourcePort = 0,
    Duration? timeout,
  }) async => inboxes.singleWhere((inbox) => inbox.host == host).connect();
}

class _ImapInbox {
  _ImapInbox(this.index);

  final int index;
  final connections = <_ImapSocket>[];
  bool _hasNewMail = false;

  String get host => 'imap$index.example.com';
  String get oldSubject => 'Existing mail for account $index';
  String get newSubject => 'New mail for account $index';

  RealAccount get account => RealAccount(
    MailAccount.fromManualSettings(
      name: 'Account $index',
      email: 'account$index@example.com',
      password: 'test-password',
      incomingHost: host,
      incomingSocketType: SocketType.plainNoStartTls,
      outgoingHost: 'smtp.example.com',
    ),
  );

  _ImapSocket connect() {
    final socket = _ImapSocket(this);
    connections.add(socket);
    return socket;
  }

  void expireConnectionAndDeliverMail() {
    // Simulate a dropped socket without delivering a close event to the app.
    connections.single.expired = true;
    _hasNewMail = true;
  }

  int get _messageCount => _hasNewMail ? 2 : 1;

  String _envelope(int sequenceId, String subject) =>
      '* $sequenceId FETCH (UID $sequenceId FLAGS (\\Seen) ENVELOPE '
      '("Mon, 1 Jun 2026 10:0$sequenceId:00 +0000" "$subject" '
      '(("Sender" NIL "sender" "example.com")) NIL NIL NIL NIL NIL '
      'NIL "<$index-$sequenceId@example.com>"))\r\n';

  String reply(String tag, String command) {
    final completion = '$tag OK done\r\n';
    return switch (command.split(' ').first) {
      'LOGIN' => completion,
      'LIST' => '* LIST (\\HasNoChildren) "/" INBOX\r\n$completion',
      'SELECT' =>
        '* $_messageCount EXISTS\r\n'
            '* OK [UIDVALIDITY 1] valid\r\n'
            '* OK [UIDNEXT ${_messageCount + 1}] next\r\n$completion',
      'FETCH' =>
        _envelope(1, oldSubject) +
            (_hasNewMail ? _envelope(2, newSubject) : '') +
            completion,
      'UID' when command.startsWith('UID FETCH 2:') && _hasNewMail =>
        _envelope(2, newSubject) + completion,
      _ => throw StateError('Unexpected IMAP command: $command'),
    };
  }
}

class _ImapSocket implements Socket {
  _ImapSocket(this.inbox) {
    _reply('* OK [CAPABILITY IMAP4rev1 IDLE] ready\r\n');
  }

  final _ImapInbox inbox;
  // Complete cancellation in the widget test's fake clock zone.
  final _input = StreamController<Uint8List>(onCancel: () async {});
  final commands = <String>[];
  String? _idleTag;
  bool expired = false;

  void _reply(String text) => _input.add(Uint8List.fromList(text.codeUnits));

  @override
  void write(Object? object) {
    final line = object.toString().trim();
    if (expired) return;
    if (line == 'DONE') {
      _reply('$_idleTag OK IDLE done\r\n');
      _idleTag = null;
      return;
    }
    final tagEnd = line.indexOf(' ');
    final tag = line.substring(0, tagEnd);
    final command = line.substring(tagEnd + 1);
    commands.add(command);
    if (command == 'IDLE') {
      _idleTag = tag;
      _reply('+ idling\r\n');
    } else {
      _reply(inbox.reply(tag, command));
    }
  }

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {
    unawaited(_input.close());
  }

  @override
  void destroy() => unawaited(close());

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _input.stream.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

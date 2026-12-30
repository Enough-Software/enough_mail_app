import 'dart:async';

import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/model.dart';
import 'package:enough_mail_app/src/models/message.dart';
import 'package:enough_mail_app/src/models/message_source.dart';
import 'package:enough_mail_app/src/notification/provider.dart';
import 'package:enough_mail_app/src/notification/service.dart';
import 'package:enough_mail_app/src/routes/routes.dart';
import 'package:enough_mail_app/src/screens/message_details_screen.dart';
import 'package:enough_mail_app/src/widgets/attachment_chip.dart';
import 'package:enough_mail_app/src/widgets/message_overview_content.dart';
import 'package:enough_mail_flutter/enough_mail_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8'
    '/x8AAwMCAO+ip1sAAAAASUVORK5CYII=';

void main() {
  testWidgets(
    'lists inline files alongside regular attachments, not the body',
    (tester) async {
      final message = _message(
        MimeMessage.parseFromText(
          'Subject: Mixed attachments\r\n'
          'MIME-Version: 1.0\r\n'
          'Content-Type: multipart/mixed; boundary="mixed"\r\n\r\n'
          '--mixed\r\n'
          'Content-Type: text/plain\r\n'
          'Content-Disposition: inline\r\n\r\n'
          'The message body\r\n'
          '--mixed\r\n'
          'Content-Type: image/png\r\n'
          'Content-Disposition: inline; filename="photo.png"\r\n'
          'Content-Transfer-Encoding: base64\r\n\r\n'
          '$_png\r\n'
          '--mixed\r\n'
          'Content-Type: text/plain\r\n'
          'Content-Disposition: inline; filename="notes.txt"\r\n\r\n'
          'Notes\r\n'
          '--mixed\r\n'
          'Content-Type: application/octet-stream\r\n'
          'Content-Disposition: attachment; filename="data.bin"\r\n\r\n'
          'Data\r\n'
          '--mixed--\r\n',
        )..isSeen = true,
      );
      await _pumpDetails(tester, message);

      final chips = tester.widgetList<AttachmentChip>(
        find.byType(AttachmentChip),
      );
      expect(
        chips.map((chip) => chip.info.fileName),
        unorderedEquals(['photo.png', 'notes.txt', 'data.bin']),
      );
    },
  );

  testWidgets('an inline-only message has a paperclip in the overview', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MessageOverviewContent(
            message: _message(_inlinePhoto()),
            isSentMessage: false,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.attach_file), findsOneWidget);
  });

  testWidgets('opens a single-part inline image from its attachment chip', (
    tester,
  ) async {
    await _pumpDetails(tester, _message(_inlinePhoto()..isSeen = true));

    await _openPhotoAttachment(tester);
  });

  testWidgets('shows an inline-only attachment after downloading the message', (
    tester,
  ) async {
    final download = Completer<MimeMessage>();
    final message = _message(
      MimeMessage.fromEnvelope(Envelope(subject: 'Inline photo'))
        ..isSeen = true,
      download: download.future,
    );
    await _pumpDetails(tester, message);
    expect(find.byType(AttachmentChip), findsNothing);

    // No seen flag in the fetch response: attachments must trigger the refresh.
    download.complete(_inlinePhoto());
    await tester.pumpAndSettle();

    await _openPhotoAttachment(tester);
  });
}

MimeMessage _inlinePhoto() => MimeMessage.parseFromText(
  'Subject: Inline photo\r\n'
  'Content-Type: image/png\r\n'
  'Content-Disposition: inline; filename="photo.png"\r\n'
  'Content-Transfer-Encoding: base64\r\n\r\n'
  '$_png\r\n',
);

Message _message(MimeMessage mime, {Future<MimeMessage>? download}) {
  final source = _MessageSource(download);

  return source.singleMessage = Message(mime, source, 0);
}

Future<void> _pumpDetails(WidgetTester tester, Message message) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => MessageDetailsScreen(message: message),
      ),
      GoRoute(
        path: '/media',
        name: Routes.interactiveMedia,
        builder: (_, state) {
          final media = state.extra! as InteractiveMediaWidget;

          return Scaffold(body: Text('Opened ${media.mediaProvider.name}'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(_Notifications()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // Render the header without waiting for the body renderer's native WebView.
  await tester.pump();
  await tester.pump();
}

Future<void> _openPhotoAttachment(WidgetTester tester) async {
  final chip = find.byType(AttachmentChip);
  expect(chip, findsOneWidget);
  expect(tester.widget<AttachmentChip>(chip).info.fileName, 'photo.png');
  final preview = find.descendant(
    of: chip,
    matching: find.byType(PreviewMediaWidget),
  );
  expect(preview, findsOneWidget);
  await tester.tap(preview);
  await tester.pumpAndSettle();
  expect(find.text('Opened photo.png'), findsOneWidget);
}

class _MessageSource extends SingleMessageSource {
  _MessageSource(this.download) : super(null, account: UnifiedAccount([]));

  final Future<MimeMessage>? download;

  @override
  Future<MimeMessage> fetchMessageContents(
    Message message, {
    int? maxSize,
    bool markAsSeen = false,
    List<MediaToptype>? includedInlineTypes,
    Duration? responseTimeout,
  }) => download!;
}

class _Notifications extends Mock implements NotificationService {}

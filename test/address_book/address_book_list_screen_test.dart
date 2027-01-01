import 'package:enough_mail/enough_mail.dart';
import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/address_book/list_screen.dart';
import 'package:enough_mail_app/src/address_book/model.dart';
import 'package:enough_mail_app/src/address_book/provider.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
import 'package:enough_mail_app/src/widgets/recipient_input_field.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'tabs and import menu have contrast in ${brightness.name} mode',
      (tester) async {
        await _start(
          tester,
          theme: ThemeData(
            useMaterial3: false,
            brightness: brightness,
            primarySwatch: Colors.green,
          ),
        );
        final text = AppLocalizationsEn();
        _expectContrast(tester, find.text(text.addressBookContactsTab));
        _expectContrast(tester, find.text(text.addressBookGroupTitle));

        final more = find.byIcon(Icons.more_vert);
        _expectContrast(tester, more, minimum: 3);
        await tester.tap(more);
        await tester.pumpAndSettle();
        _expectContrast(tester, find.text(text.addressBookImportFromNative));
        _expectContrast(tester, find.text(text.addressBookImportFromSentMail));
      },
    );
  }

  testWidgets('debounces from the last edit and shares the query across tabs', (
    tester,
  ) async {
    await _start(tester);
    final field = find.byType(TextField);

    await tester.enterText(field, 'te');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(field, 'team');
    await tester.pump(const Duration(milliseconds: 299));
    expect(find.text('Personal contact'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Team contact'), findsOneWidget);
    expect(find.text('Personal contact'), findsNothing);

    await tester.tap(find.text(AppLocalizationsEn().addressBookGroupTitle));
    await tester.pumpAndSettle();
    expect(find.text('Team group'), findsOneWidget);
    expect(find.text('Personal group'), findsNothing);
    expect(tester.widget<TextField>(field).controller!.text, 'team');
  });

  testWidgets('recipient field picks contact emails and groups', (
    tester,
  ) async {
    final recipients = [MailAddress(null, 'TEAM@EXAMPLE.COM')];
    final text = AppLocalizationsEn();
    await _start(
      tester,
      home: Scaffold(body: RecipientInputField(addresses: recipients)),
    );
    final pickerButton = find.byIcon(Icons.contacts);

    await tester.tap(pickerButton);
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookTitle), findsOneWidget);
    expect(find.byTooltip(text.actionEdit), findsWidgets);
    expect(find.text('team@example.com'), findsNothing);
    await tester.tap(find.text('alternate@example.com'));
    await tester.pumpAndSettle();
    expect(recipients.last.email, 'alternate@example.com');

    await tester.tap(pickerButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.addressBookGroupTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(text.addressBookAddGroup));
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookAddGroup), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Team group'));
    await tester.pumpAndSettle();
    expect(recipients.map((address) => address.email), [
      'TEAM@EXAMPLE.COM',
      'alternate@example.com',
      'me@example.com',
    ]);
  });

  testWidgets('picker allows import and managing already-selected contacts', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final text = AppLocalizationsEn();
    final recipients = [MailAddress(null, 'me@example.com')];
    await _start(
      tester,
      home: Scaffold(body: RecipientInputField(addresses: recipients)),
    );
    await tester.tap(find.byIcon(Icons.contacts));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookImportFromNative), findsOneWidget);
    await tester.tap(find.text(text.addressBookImportFromSentMail));
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookImportNoneFound), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(text.addressBookAddEntry));
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookAddEntry), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final contactRow = find.ancestor(
      of: find.text('Personal contact'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(
        of: contactRow,
        matching: find.byTooltip(text.actionEdit),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(text.addressBookEditEntry), findsOneWidget);
    await tester.tap(find.byTooltip(text.actionDone));
    await tester.pumpAndSettle();

    expect(find.text(text.addressBookTitle), findsOneWidget);
    expect(recipients.single.email, 'me@example.com');
  });

  testWidgets('canceling group creation returns to the selected contacts', (
    tester,
  ) async {
    await _start(tester);
    expect(find.byIcon(Icons.group_add), findsNothing);
    await tester.longPress(find.text('Team contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.group_add));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Team contact'), findsOneWidget);
    expect(find.text('Team group'), findsNothing);
    expect(find.byIcon(Icons.group_add), findsOneWidget);
  });

  testWidgets(
    'creates a group with all selected contacts and email addresses',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final text = AppLocalizationsEn();
      final recipients = <MailAddress>[];
      await _start(
        tester,
        home: Scaffold(body: RecipientInputField(addresses: recipients)),
      );
      await tester.tap(find.byIcon(Icons.contacts));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(text.addressBookSelectContacts));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.group_add), findsNothing);
      await tester.tap(find.text('Team contact'));
      await tester.tap(find.text('Personal contact'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.group_add));
      await tester.pumpAndSettle();

      expect(find.text('Team contact'), findsOneWidget);
      expect(find.text('Personal contact'), findsOneWidget);
      for (final email in ['team@example.com', 'alternate@example.com']) {
        final checkbox = find.widgetWithText(CheckboxListTile, email);
        expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
      }
      await tester.enterText(find.byType(TextField).first, 'New group');
      await tester.tap(find.byTooltip(text.actionSave));
      await tester.pumpAndSettle();

      expect(find.text('New group'), findsOneWidget);
      expect(find.text('Team contact'), findsNothing);
      await tester.tap(find.text('New group'));
      await tester.pumpAndSettle();
      expect(recipients.map((address) => address.email), [
        'team@example.com',
        'alternate@example.com',
        'me@example.com',
      ]);
    },
  );

  testWidgets('submits immediately and clear cancels a pending search', (
    tester,
  ) async {
    await _start(tester);
    final field = find.byType(TextField);

    await tester.enterText(field, 'team');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text('Personal contact'), findsNothing);

    await tester.enterText(field, 'missing');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.text('Personal contact'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Team contact'), findsOneWidget);
    expect(find.text('Personal contact'), findsOneWidget);
  });
}

void _expectContrast(
  WidgetTester tester,
  Finder finder, {
  double minimum = 4.5,
}) {
  final richText = find.descendant(of: finder, matching: find.byType(RichText));
  final foreground = tester.widget<RichText>(richText).text.style!.color!;
  Color? background;
  tester.element(richText).visitAncestorElements((element) {
    final material = element.widget;
    if (material is Material && material.color?.a == 1) {
      background = material.color;
      return false;
    }
    return true;
  });
  expect(background, isNotNull);
  final foregroundLuminance = Color.alphaBlend(
    foreground,
    background!,
  ).computeLuminance();
  final backgroundLuminance = background!.computeLuminance();
  final luminances = [foregroundLuminance, backgroundLuminance]..sort();
  expect(
    (luminances.last + 0.05) / (luminances.first + 0.05),
    greaterThanOrEqualTo(minimum),
    reason: '$finder',
  );
}

Future<void> _start(
  WidgetTester tester, {
  ThemeData? theme,
  Widget home = const AddressBookScreen(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hasAccountWithErrorProvider.overrideWithValue(false),
        addressBookProvider.overrideWith(_TestAddressBookNotifier.new),
      ],
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestAddressBookNotifier extends AddressBookNotifier {
  @override
  AddressBook build() => const AddressBook(
    entries: [
      Contact(
        id: '1',
        name: 'Team contact',
        emails: ['team@example.com', 'alternate@example.com'],
      ),
      Contact(id: '2', name: 'Personal contact', emails: ['me@example.com']),
    ],
    groups: [
      ContactGroup(id: '3', name: 'Team group', entryIds: ['1', '2']),
      ContactGroup(id: '4', name: 'Personal group'),
    ],
  );
}

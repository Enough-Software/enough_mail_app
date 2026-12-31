import 'package:enough_mail_app/src/account/provider.dart';
import 'package:enough_mail_app/src/address_book/list_screen.dart';
import 'package:enough_mail_app/src/address_book/model.dart';
import 'package:enough_mail_app/src/address_book/provider.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:enough_mail_app/src/localization/app_localizations_en.g.dart';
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

Future<void> _start(WidgetTester tester, {ThemeData? theme}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hasAccountWithErrorProvider.overrideWithValue(false),
        addressBookProvider.overrideWith(_TestAddressBookNotifier.new),
      ],
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const AddressBookScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestAddressBookNotifier extends AddressBookNotifier {
  @override
  AddressBook build() => const AddressBook(
    entries: [
      Contact(id: '1', name: 'Team contact', emails: ['team@example.com']),
      Contact(id: '2', name: 'Personal contact', emails: ['me@example.com']),
    ],
    groups: [
      ContactGroup(id: '3', name: 'Team group'),
      ContactGroup(id: '4', name: 'Personal group'),
    ],
  );
}

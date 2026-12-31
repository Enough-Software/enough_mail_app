import 'package:enough_mail_app/src/address_book/import_screen.dart';
import 'package:enough_mail_app/src/address_book/provider.dart';
import 'package:enough_mail_app/src/address_book/storage.dart';
import 'package:enough_mail_app/src/localization/app_localizations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as native;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('imports multiple emails into one contact', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(addressBookProvider.notifier)
        .addEntry(emails: ['existing@example.com']);

    const channel = MethodChannel('flutter_contacts');
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        channel,
        (call) async => switch (call.method) {
          'permissions.check' => 'granted',
          'crud.getAll' => [
            for (final contact in const [
              native.Contact(
                id: 'alice',
                displayName: 'Alice',
                emails: [
                  native.Email(address: 'EXISTING@example.com'),
                  native.Email(address: ' home@example.com '),
                  native.Email(address: 'HOME@example.com'),
                  native.Email(address: 'work@example.com'),
                  native.Email(address: ' '),
                ],
              ),
              native.Contact(
                id: 'bob',
                displayName: 'Bob',
                emails: [native.Email(address: 'home@example.com')],
              ),
              native.Contact(
                id: 'already-imported',
                displayName: 'Already imported',
                emails: [native.Email(address: 'existing@example.com')],
              ),
            ])
              contact.toJson(),
          ],
          _ => throw MissingPluginException(call.method),
        },
      );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final navigator = GlobalKey<NavigatorState>();
    final theme = ThemeData(useMaterial3: false, primarySwatch: Colors.green);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigator,
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(),
        ),
      ),
    );
    navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) => const AddressBookImportScreen(
          source: AddressBookImportSource.nativeContacts,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    expect(find.text('home@example.com\nwork@example.com'), findsOneWidget);
    final confirm = find.text('Import 2');
    expect(confirm, findsOneWidget);

    // Both actions use the on-surface color of the app bar.
    final colors = theme.colorScheme;
    final appBarContext = tester.element(find.byType(AppBar));
    expect(Theme.of(appBarContext).appBarTheme.backgroundColor, colors.surface);
    expect(
      DefaultTextStyle.of(tester.element(confirm)).style.color,
      colors.onSurface,
    );
    final deselect = tester.element(find.byIcon(Icons.deselect));
    expect(IconTheme.of(deselect).color, colors.onSurface);

    // Contacts that share a primary email can still be selected independently.
    await tester.tap(find.text('Bob'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import 1'));
    await tester.pumpAndSettle();

    expect(find.text('Imported 1 contacts'), findsOneWidget);
    final book = await AddressBookStorage.load();
    expect(book.entries, hasLength(2));
    final alice = book.entries.singleWhere((entry) => entry.name == 'Alice');
    expect(alice.emails, ['home@example.com', 'work@example.com']);
  });
}

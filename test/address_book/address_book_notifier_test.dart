import 'package:enough_mail_app/src/address_book/model.dart';
import 'package:enough_mail_app/src/address_book/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// ---------------------------------------------------------------------------
// Fake notifier — bypasses FlutterSecureStorage (a native plugin unavailable
// in the test environment). Mirrors the real logic but stores in memory only.
// ---------------------------------------------------------------------------
class _FakeAddressBookNotifier extends AddressBookNotifier {
  var _idCounter = 0;

  String _nextId() => 'test_${++_idCounter}';

  @override
  Future<void> init() async {
    // No-op: start with the empty state supplied by build().
  }

  @override
  Future<Contact> addEntry({
    required List<String> emails,
    String? name,
    String? nickname,
    String? phone,
    String? address,
    String? gender,
    DateTime? birthday,
    bool birthdayHasYear = true,
    DateTime? anniversary,
    bool anniversaryHasYear = true,
    String? photoBase64,
  }) async {
    final entry = Contact(
      id: _nextId(),
      emails: emails,
      name: name,
      nickname: nickname,
      phone: phone,
      address: address,
      gender: gender,
      birthday: birthday,
      birthdayHasYear: birthdayHasYear,
      anniversary: anniversary,
      anniversaryHasYear: anniversaryHasYear,
      photoBase64: photoBase64,
    );
    state = state.withEntry(entry);
    return entry;
  }

  @override
  Future<void> updateEntry(Contact updated) async {
    state = state.withUpdatedEntry(updated);
  }

  @override
  Future<void> deleteEntry(String id) async {
    state = state.withoutEntry(id);
  }
}

// ---------------------------------------------------------------------------
// Helper to create a container with the fake notifier
// ---------------------------------------------------------------------------
ProviderContainer _makeContainer() {
  final container = ProviderContainer(
    overrides: [addressBookProvider.overrideWith(_FakeAddressBookNotifier.new)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('AddressBookNotifier', () {
    // -------------------------------------------------------------------------
    group('initial state', () {
      test('starts with an empty address book', () {
        final container = _makeContainer();
        expect(container.read(addressBookProvider).entries, isEmpty);
      });
    });

    // -------------------------------------------------------------------------
    group('addEntry', () {
      test('adds an entry and updates the state', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(emails: ['alice@example.com'], name: 'Alice');

        final book = container.read(addressBookProvider);
        expect(book.entries, hasLength(1));
        expect(book.entries.first.primaryEmail, 'alice@example.com');
        expect(book.entries.first.name, 'Alice');
      });

      test('returns the newly created entry', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final entry = await notifier.addEntry(
          emails: ['bob@example.com'],
          name: 'Bob',
        );

        expect(entry.primaryEmail, 'bob@example.com');
        expect(entry.name, 'Bob');
        expect(entry.id, isNotEmpty);
      });

      test('assigns a unique id to each entry', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final a = await notifier.addEntry(emails: ['a@b.com']);
        final b = await notifier.addEntry(emails: ['c@d.com']);

        expect(a.id, isNot(equals(b.id)));
      });

      test('stores multiple emails on a single entry', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final entry = await notifier.addEntry(
          emails: ['work@corp.com', 'home@personal.com'],
          name: 'Alice',
        );

        expect(entry.emails, ['work@corp.com', 'home@personal.com']);
        final inBook = container.read(addressBookProvider).entries.first;
        expect(inBook.emails, entry.emails);
      });

      test('multiple addEntry calls keep all entries', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(emails: ['a@b.com'], name: 'Alice');
        await notifier.addEntry(emails: ['b@c.com'], name: 'Bob');
        await notifier.addEntry(emails: ['c@d.com'], name: 'Carol');

        expect(container.read(addressBookProvider).entries, hasLength(3));
      });

      test('entries are sorted after adding', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(emails: ['z@b.com'], name: 'Zara');
        await notifier.addEntry(emails: ['a@b.com'], name: 'Alice');

        final names = container
            .read(addressBookProvider)
            .entries
            .map((e) => e.name);
        expect(names, ['Alice', 'Zara']);
      });

      test('forwards all optional fields to the created entry', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);
        final bday = DateTime(1990, 6, 15);

        final entry = await notifier.addEntry(
          emails: ['a@b.com'],
          name: 'Alice',
          nickname: 'Ali',
          phone: '+1234',
          address: '1 Main St',
          gender: 'female',
          birthday: bday,
          photoBase64: 'dGVzdA==',
        );

        expect(entry.nickname, 'Ali');
        expect(entry.phone, '+1234');
        expect(entry.address, '1 Main St');
        expect(entry.gender, 'female');
        expect(entry.birthday, bday);
        expect(entry.photoBase64, 'dGVzdA==');
      });
    });

    // -------------------------------------------------------------------------
    group('updateEntry', () {
      test('replaces the entry with matching id', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final original = await notifier.addEntry(
          emails: ['old@b.com'],
          name: 'Alice',
        );

        await notifier.updateEntry(
          original.copyWith(emails: ['new@b.com'], name: 'Alice Updated'),
        );

        final entries = container.read(addressBookProvider).entries;
        expect(entries, hasLength(1));
        expect(entries.first.primaryEmail, 'new@b.com');
        expect(entries.first.name, 'Alice Updated');
      });

      test('preserves other entries when updating one', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(emails: ['a@b.com'], name: 'Alice');
        final bob = await notifier.addEntry(emails: ['b@c.com'], name: 'Bob');

        await notifier.updateEntry(bob.copyWith(emails: ['bob.new@c.com']));

        final entries = container.read(addressBookProvider).entries;
        expect(entries, hasLength(2));
        expect(entries.any((e) => e.name == 'Alice'), isTrue);
        expect(entries.any((e) => e.primaryEmail == 'bob.new@c.com'), isTrue);
      });

      test('re-sorts entries when display name changes', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final alice = await notifier.addEntry(
          emails: ['a@b.com'],
          name: 'Alice',
        );
        await notifier.addEntry(emails: ['c@d.com'], name: 'Charlie');

        await notifier.updateEntry(alice.copyWith(name: 'Zebra'));

        final names = container
            .read(addressBookProvider)
            .entries
            .map((e) => e.name);
        expect(names, ['Charlie', 'Zebra']);
      });

      test('can add email addresses to an existing entry', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final entry = await notifier.addEntry(
          emails: ['work@corp.com'],
          name: 'Alice',
        );

        await notifier.updateEntry(
          entry.copyWith(emails: [...entry.emails, 'home@personal.com']),
        );

        final updated = container.read(addressBookProvider).entries.first;
        expect(updated.emails, ['work@corp.com', 'home@personal.com']);
      });

      test('can clear nullable fields by setting them to null', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final entry = await notifier.addEntry(
          emails: ['a@b.com'],
          name: 'Alice',
          birthday: DateTime(1990),
          photoBase64: 'dGVzdA==',
        );

        await notifier.updateEntry(
          entry.copyWith(birthday: null, photoBase64: null),
        );

        final updated = container.read(addressBookProvider).entries.first;
        expect(updated.birthday, isNull);
        expect(updated.photoBase64, isNull);
      });
    });

    // -------------------------------------------------------------------------
    group('deleteEntry', () {
      test('removes the entry with the given id', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final entry = await notifier.addEntry(
          emails: ['a@b.com'],
          name: 'Alice',
        );
        await notifier.deleteEntry(entry.id);

        expect(container.read(addressBookProvider).entries, isEmpty);
      });

      test('preserves other entries when deleting one', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final alice = await notifier.addEntry(
          emails: ['a@b.com'],
          name: 'Alice',
        );
        await notifier.addEntry(emails: ['b@c.com'], name: 'Bob');

        await notifier.deleteEntry(alice.id);

        final entries = container.read(addressBookProvider).entries;
        expect(entries, hasLength(1));
        expect(entries.first.name, 'Bob');
      });

      test('is a no-op when id does not exist', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(emails: ['a@b.com'], name: 'Alice');
        await notifier.deleteEntry('nonexistent_id');

        expect(container.read(addressBookProvider).entries, hasLength(1));
      });
    });

    // -------------------------------------------------------------------------
    group('search via state', () {
      test('search reflects all added entries', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        await notifier.addEntry(
          emails: ['alice@work.com', 'alice@home.com'],
          name: 'Alice',
        );
        await notifier.addEntry(emails: ['bob@example.com'], name: 'Bob');

        final book = container.read(addressBookProvider);
        expect(book.search('work'), hasLength(1));
        expect(book.search('work').first.name, 'Alice');
        expect(book.search(''), hasLength(2));
      });

      test('search reflects deletions', () async {
        final container = _makeContainer();
        final notifier = container.read(addressBookProvider.notifier);

        final alice = await notifier.addEntry(
          emails: ['alice@b.com'],
          name: 'Alice',
        );
        await notifier.addEntry(emails: ['bob@b.com'], name: 'Bob');

        await notifier.deleteEntry(alice.id);

        final book = container.read(addressBookProvider);
        expect(book.search('alice'), isEmpty);
        expect(book.search('bob'), hasLength(1));
      });
    });
  });
}

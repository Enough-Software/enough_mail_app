import 'dart:convert';

import 'package:enough_mail_app/src/address_book/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  Contact entry({
    String id = '1',
    List<String>? emails,
    String? name,
    String? nickname,
  }) => Contact(
    id: id,
    emails: emails ?? ['test@example.com'],
    name: name,
    nickname: nickname,
  );

  Contact namedEntry(String id, String email, {String? name}) =>
      Contact(id: id, emails: [email], name: name);

  group('ContactGroup email addresses', () {
    test('existing groups still use only primary email addresses', () {
      final book = AddressBook(
        entries: [
          entry(emails: ['primary@example.com', 'alternate@example.com']),
        ],
      );
      final group = ContactGroup.fromJson({
        'id': 'group',
        'name': 'Group',
        'entryIds': ['1'],
      });
      expect(book.groupMemberEmails(group), ['primary@example.com']);
    });

    test(
      'explicit email selection survives storage and ignores removed emails',
      () {
        final book = AddressBook(
          entries: [
            entry(emails: ['primary@example.com', 'alternate@example.com']),
          ],
        );
        const group = ContactGroup(
          id: 'group',
          name: 'Group',
          entryIds: ['1'],
          memberEmails: {
            '1': ['alternate@example.com', 'removed@example.com'],
          },
        );
        final json = jsonDecode(jsonEncode(group)) as Map<String, dynamic>;
        expect(book.groupMemberEmails(ContactGroup.fromJson(json)), [
          'alternate@example.com',
        ]);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // AddressBookEntry
  // ---------------------------------------------------------------------------
  group('AddressBookEntry', () {
    group('primaryEmail', () {
      test('returns first email when list is non-empty', () {
        final e = entry(emails: ['first@example.com', 'second@example.com']);
        expect(e.primaryEmail, 'first@example.com');
      });

      test('returns empty string when emails list is empty', () {
        final e = entry(emails: []);
        expect(e.primaryEmail, '');
      });
    });

    group('displayName', () {
      test('returns name when set and non-empty', () {
        final e = entry(emails: ['a@b.com'], name: 'Alice');
        expect(e.displayName, 'Alice');
      });

      test('falls back to primaryEmail when name is null', () {
        final e = entry(emails: ['alice@example.com']);
        expect(e.displayName, 'alice@example.com');
      });

      test('falls back to primaryEmail when name is an empty string', () {
        final e = entry(emails: ['alice@example.com'], name: '');
        expect(e.displayName, 'alice@example.com');
      });

      test('returns empty string when both name and emails are empty', () {
        final e = entry(emails: []);
        expect(e.displayName, '');
      });
    });

    group('copyWith', () {
      test('updates emails list', () {
        final e = entry(emails: ['old@example.com']);
        final updated = e.copyWith(
          emails: ['new@example.com', 'extra@example.com'],
        );
        expect(updated.emails, ['new@example.com', 'extra@example.com']);
        expect(updated.id, e.id);
      });

      test('preserves unspecified fields', () {
        final e = entry(emails: ['a@b.com'], name: 'Alice', nickname: 'Ali');
        final updated = e.copyWith(emails: ['new@b.com']);
        expect(updated.name, 'Alice');
        expect(updated.nickname, 'Ali');
      });

      test('can set nullable fields to null via freezed copyWith', () {
        final e = Contact(
          id: '1',
          emails: ['a@b.com'],
          name: 'Alice',
          birthday: DateTime(1990),
        );
        // Freezed-generated copyWith supports setting nullable fields to null.
        final cleared = e.copyWith(name: null, birthday: null);
        expect(cleared.name, isNull);
        expect(cleared.birthday, isNull);
      });

      test('birthdayHasYear defaults are preserved', () {
        final e = entry();
        expect(e.birthdayHasYear, isTrue);
        expect(e.anniversaryHasYear, isTrue);
        final updated = e.copyWith(birthdayHasYear: false);
        expect(updated.birthdayHasYear, isFalse);
        expect(updated.anniversaryHasYear, isTrue);
      });
    });

    group('JSON serialization', () {
      test('toJson / fromJson round-trips all fields', () {
        final original = Contact(
          id: 'abc123',
          emails: ['a@b.com', 'c@d.com'],
          name: 'Alice',
          nickname: 'Ali',
          phone: '+1234',
          address: '1 Main St',
          gender: 'female',
          birthday: DateTime(1990, 6, 15),
          anniversary: DateTime(2015, 3, 20),
          anniversaryHasYear: false,
          photoBase64: 'dGVzdA==',
        );
        final restored = Contact.fromJson(original.toJson());
        expect(restored, original);
      });

      test('fromJson provides default values for omitted optional fields', () {
        final e = Contact.fromJson({
          'id': '1',
          'emails': ['x@y.com'],
        });
        expect(e.id, '1');
        expect(e.emails, ['x@y.com']);
        expect(e.name, isNull);
        expect(e.nickname, isNull);
        expect(e.phone, isNull);
        expect(e.address, isNull);
        expect(e.gender, isNull);
        expect(e.birthday, isNull);
        expect(e.birthdayHasYear, isTrue);
        expect(e.anniversary, isNull);
        expect(e.anniversaryHasYear, isTrue);
        expect(e.photoBase64, isNull);
      });

      test('toJson serializes DateTime as ISO-8601', () {
        final e = Contact(
          id: '1',
          emails: ['a@b.com'],
          birthday: DateTime(1985, 12, 31),
        );
        final json = e.toJson();
        expect(json['birthday'], '1985-12-31T00:00:00.000');
      });
    });

    group('equality', () {
      test('two entries with the same data are equal', () {
        final a = entry(emails: ['a@b.com'], name: 'Alice');
        final b = entry(emails: ['a@b.com'], name: 'Alice');
        expect(a, equals(b));
      });

      test('entries with different ids are not equal', () {
        final a = entry(emails: ['a@b.com']);
        final b = entry(id: '2', emails: ['a@b.com']);
        expect(a, isNot(equals(b)));
      });
    });
  });

  // ---------------------------------------------------------------------------
  // AddressBook
  // ---------------------------------------------------------------------------
  group('AddressBook', () {
    test('is empty by default', () {
      expect(const AddressBook().entries, isEmpty);
    });

    // -------------------------------------------------------------------------
    group('withEntry', () {
      test('adds a single entry', () {
        final book = const AddressBook().withEntry(namedEntry('1', 'a@b.com'));
        expect(book.entries, hasLength(1));
        expect(book.entries.first.id, '1');
      });

      test('entries are sorted by displayName ascending, case-insensitive', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'z@b.com', name: 'Zara'))
            .withEntry(namedEntry('2', 'a@b.com', name: 'alice'))
            .withEntry(namedEntry('3', 'm@b.com', name: 'Mike'));
        expect(book.entries.map((e) => e.name), ['alice', 'Mike', 'Zara']);
      });

      test('entries without names are sorted by email', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'zara@example.com'))
            .withEntry(namedEntry('2', 'alice@example.com'));
        expect(book.entries.map((e) => e.primaryEmail), [
          'alice@example.com',
          'zara@example.com',
        ]);
      });

      test('adding entries is immutable — original is unchanged', () {
        const original = AddressBook();
        final modified = original.withEntry(namedEntry('1', 'a@b.com'));
        expect(original.entries, isEmpty);
        expect(modified.entries, hasLength(1));
      });
    });

    // -------------------------------------------------------------------------
    group('withUpdatedEntry', () {
      test('replaces the entry with the matching id', () {
        var book = const AddressBook().withEntry(
          namedEntry('1', 'old@b.com', name: 'Alice'),
        );
        book = book.withUpdatedEntry(
          namedEntry('1', 'new@b.com', name: 'Alice'),
        );
        expect(book.entries, hasLength(1));
        expect(book.entries.first.primaryEmail, 'new@b.com');
      });

      test('re-sorts entries after update changes the display name', () {
        var book = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com', name: 'Alice'))
            .withEntry(namedEntry('2', 'z@b.com', name: 'Zara'));
        book = book.withUpdatedEntry(namedEntry('2', 'z@b.com', name: 'Bob'));
        expect(book.entries.map((e) => e.name), ['Alice', 'Bob']);
      });

      test('is a no-op when id does not exist', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com'))
            .withUpdatedEntry(namedEntry('99', 'x@y.com'));
        expect(book.entries, hasLength(1));
        expect(book.entries.first.id, '1');
      });
    });

    // -------------------------------------------------------------------------
    group('withoutEntry', () {
      test('removes the entry with the given id', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com'))
            .withEntry(namedEntry('2', 'b@c.com'))
            .withoutEntry('1');
        expect(book.entries, hasLength(1));
        expect(book.entries.first.id, '2');
      });

      test('is a no-op when id does not exist', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com'))
            .withoutEntry('nonexistent');
        expect(book.entries, hasLength(1));
      });

      test('removing all entries results in an empty book', () {
        final book = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com'))
            .withoutEntry('1');
        expect(book.entries, isEmpty);
      });
    });

    // -------------------------------------------------------------------------
    group('search', () {
      late AddressBook book;

      setUp(() {
        book = const AddressBook()
            .withEntry(
              Contact(
                id: '1',
                emails: ['alice@work.com', 'alice@home.com'],
                name: 'Alice',
                nickname: 'Ali',
              ),
            )
            .withEntry(namedEntry('2', 'bob@example.com', name: 'Bob'))
            .withEntry(Contact(id: '3', emails: ['carol@test.org']));
      });

      test('empty query returns all entries', () {
        expect(book.search(''), hasLength(3));
      });

      test('matches by name, case-insensitive', () {
        expect(book.search('ali').map((e) => e.id), contains('1'));
        expect(book.search('ALI').map((e) => e.id), contains('1'));
        expect(book.search('bob').map((e) => e.id), contains('2'));
      });

      test('matches by nickname', () {
        expect(book.search('Ali').map((e) => e.id), contains('1'));
      });

      test('matches by email', () {
        expect(book.search('work').map((e) => e.id), contains('1'));
        expect(book.search('example').map((e) => e.id), contains('2'));
        expect(book.search('test.org').map((e) => e.id), contains('3'));
      });

      test('matches across multiple emails of the same entry', () {
        final results = book.search('home');
        expect(results, hasLength(1));
        expect(results.first.id, '1');
      });

      test('returns empty list when nothing matches', () {
        expect(book.search('xyz_no_match'), isEmpty);
      });

      test('partial email match works', () {
        expect(book.search('bob@'), hasLength(1));
        expect(book.search('bob@').first.id, '2');
      });
    });

    // -------------------------------------------------------------------------
    group('JSON serialization', () {
      test('toJson / fromJson round-trip preserves all entries', () {
        final original = const AddressBook()
            .withEntry(namedEntry('1', 'a@b.com', name: 'Alice'))
            .withEntry(namedEntry('2', 'b@c.com', name: 'Bob'));

        // Must go through jsonEncode/jsonDecode to normalize nested objects
        // to Map<String, dynamic> before passing to fromJson.
        final restored = AddressBook.fromJson(
          jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
        );

        expect(restored.entries, hasLength(2));
        expect(restored.entries.map((e) => e.id).toSet(), {'1', '2'});
      });

      test('fromJson maintains sort order', () {
        final original = const AddressBook()
            .withEntry(namedEntry('1', 'z@b.com', name: 'Zara'))
            .withEntry(namedEntry('2', 'a@b.com', name: 'Alice'));
        final restored = AddressBook.fromJson(
          jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
        );
        expect(restored.entries.map((e) => e.name), ['Alice', 'Zara']);
      });

      test('toJson produces a map with an entries key', () {
        final book = const AddressBook().withEntry(
          namedEntry('1', 'a@b.com', name: 'Alice'),
        );
        final json = book.toJson();
        expect(json, isA<Map<String, dynamic>>());
        expect(json['entries'], isA<List>());
        expect(json['entries'] as List, hasLength(1));
        // ignore: avoid_dynamic_calls
        expect(json['entries'][0]['id'], '1');
        // ignore: avoid_dynamic_calls
        expect(json['entries'][0]['name'], 'Alice');
        // ignore: avoid_dynamic_calls
        expect(json['entries'][0]['emails'], ['a@b.com']);
      });
    });

    // -------------------------------------------------------------------------
    group('value equality', () {
      test('two books with identical entries are equal', () {
        final a = const AddressBook().withEntry(namedEntry('1', 'a@b.com'));
        final b = const AddressBook().withEntry(namedEntry('1', 'a@b.com'));
        expect(a, equals(b));
      });

      test('books with different entries are not equal', () {
        final a = const AddressBook().withEntry(namedEntry('1', 'a@b.com'));
        final b = const AddressBook().withEntry(namedEntry('2', 'x@y.com'));
        expect(a, isNot(equals(b)));
      });
    });
  });
}

import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'model.dart';
import 'storage.dart';

part 'provider.g.dart';

String _generateId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));

  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// Manages the address book state
@Riverpod(keepAlive: true)
class AddressBookNotifier extends _$AddressBookNotifier {
  @override
  AddressBook build() => AddressBook();

  /// Loads the address book from storage
  Future<void> init() async {
    state = await AddressBookStorage.load();
  }

  /// Adds a new entry to the address book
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
      id: _generateId(),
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
    await AddressBookStorage.save(state);

    return entry;
  }

  /// Updates an existing entry
  Future<void> updateEntry(Contact updated) async {
    state = state.withUpdatedEntry(updated);
    await AddressBookStorage.save(state);
  }

  /// Deletes an entry by id
  Future<void> deleteEntry(String id) async {
    state = state.withoutEntry(id);
    await AddressBookStorage.save(state);
  }

  /// Adds a new group to the address book
  Future<ContactGroup> addGroup({
    required String name,
    String? description,
    required List<String> entryIds,
    Map<String, List<String>> memberEmails = const {},
  }) async {
    final group = ContactGroup(
      id: _generateId(),
      name: name,
      description: description,
      entryIds: entryIds,
      memberEmails: memberEmails,
    );
    state = state.withGroup(group);
    await AddressBookStorage.save(state);

    return group;
  }

  /// Updates an existing group
  Future<void> updateGroup(ContactGroup updated) async {
    state = state.withUpdatedGroup(updated);
    await AddressBookStorage.save(state);
  }

  /// Deletes a group by id
  Future<void> deleteGroup(String id) async {
    state = state.withoutGroup(id);
    await AddressBookStorage.save(state);
  }
}

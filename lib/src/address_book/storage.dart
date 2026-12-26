import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'model.dart';

/// Persists the [AddressBook] using [FlutterSecureStorage]
class AddressBookStorage {
  AddressBookStorage._();

  static const _key = 'address_book';
  static const _storage = FlutterSecureStorage();

  /// Loads the address book from secure storage.
  ///
  /// Returns an empty [AddressBook] if nothing is stored yet.
  static Future<AddressBook> load() async {
    final json = await _storage.read(key: _key);
    if (json == null || json.isEmpty) return AddressBook();

    return AddressBook.fromJson(jsonDecode(json));
  }

  /// Saves the [addressBook] to secure storage.
  static Future<void> save(AddressBook addressBook) async {
    await _storage.write(key: _key, value: jsonEncode(addressBook.toJson()));
  }
}

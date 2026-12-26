import 'package:freezed_annotation/freezed_annotation.dart';

part 'model.freezed.dart';
part 'model.g.dart';

/// Represents a single entry in the address book
@freezed
sealed class Contact with _$Contact {
  /// Creates a new [Contact]
  const factory Contact({
    required String id,
    required List<String> emails,
    String? name,
    String? nickname,
    String? phone,
    String? address,
    String? gender,
    DateTime? birthday,
    @Default(true) bool birthdayHasYear,
    DateTime? anniversary,
    @Default(true) bool anniversaryHasYear,
    String? photoBase64,
  }) = _Contact;
  const Contact._();

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);

  /// The primary email address (first in the list), or empty string if none
  String get primaryEmail => emails.isNotEmpty ? emails.first : '';

  /// The display label: name if available, otherwise the primary email
  String get displayName {
    final name = this.name;
    return (name != null && name.isNotEmpty) ? name : primaryEmail;
  }
}

/// The address book holding all entries (always kept sorted by display name)
@freezed
sealed class AddressBook with _$AddressBook {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory AddressBook({
    @Default(<Contact>[]) List<Contact> entries,
    @Default(<ContactGroup>[]) List<ContactGroup> groups,
  }) = _AddressBook;
  const AddressBook._();

  factory AddressBook.fromJson(Map<String, dynamic> json) =>
      _$AddressBookFromJson(json);

  static List<Contact> _sort(List<Contact> list) => List<Contact>.from(list)
    ..sort(
      (a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );

  static List<ContactGroup> _sortGroups(List<ContactGroup> list) =>
      List<ContactGroup>.from(list)
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  List<Contact> search(String query) {
    if (query.isEmpty) return entries;
    final lower = query.toLowerCase();
    return entries
        .where(
          (e) =>
              e.emails.any((email) => email.toLowerCase().contains(lower)) ||
              (e.name?.toLowerCase().contains(lower) ?? false) ||
              (e.nickname?.toLowerCase().contains(lower) ?? false),
        )
        .toList();
  }

  List<ContactGroup> searchGroups(String query) {
    if (query.isEmpty) return groups;
    final lower = query.toLowerCase();
    return groups
        .where(
          (g) =>
              g.name.toLowerCase().contains(lower) ||
              (g.description?.toLowerCase().contains(lower) ?? false),
        )
        .toList();
  }

  AddressBook withEntry(Contact entry) =>
      copyWith(entries: _sort([...entries, entry]));

  AddressBook withUpdatedEntry(Contact updated) => copyWith(
    entries: _sort(
      entries.map((e) => e.id == updated.id ? updated : e).toList(),
    ),
  );

  AddressBook withoutEntry(String id) =>
      copyWith(entries: entries.where((e) => e.id != id).toList());

  AddressBook withGroup(ContactGroup group) =>
      copyWith(groups: _sortGroups([...groups, group]));

  AddressBook withUpdatedGroup(ContactGroup updated) => copyWith(
    groups: _sortGroups(
      groups.map((g) => g.id == updated.id ? updated : g).toList(),
    ),
  );

  AddressBook withoutGroup(String id) =>
      copyWith(groups: groups.where((g) => g.id != id).toList());

  /// Returns the primary [MailAddress] for every member of [group].
  List<String> groupMemberEmails(ContactGroup group) => group.entryIds
      .map((id) => entries.where((e) => e.id == id).firstOrNull)
      .whereType<Contact>()
      .where((e) => e.primaryEmail.isNotEmpty)
      .map((e) => e.primaryEmail)
      .toList();
}

/// A named group of address book contacts
@freezed
sealed class ContactGroup with _$ContactGroup {
  /// Creates a new [ContactGroup]
  const factory ContactGroup({
    required String id,
    required String name,
    String? description,
    @Default(<String>[]) List<String> entryIds,
  }) = _ContactGroup;
  const ContactGroup._();

  factory ContactGroup.fromJson(Map<String, dynamic> json) =>
      _$ContactGroupFromJson(json);
}

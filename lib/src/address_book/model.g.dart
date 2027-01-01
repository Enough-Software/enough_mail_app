// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Contact _$ContactFromJson(Map<String, dynamic> json) => _Contact(
  id: json['id'] as String,
  emails: (json['emails'] as List<dynamic>).map((e) => e as String).toList(),
  name: json['name'] as String?,
  nickname: json['nickname'] as String?,
  phone: json['phone'] as String?,
  address: json['address'] as String?,
  gender: json['gender'] as String?,
  birthday: json['birthday'] == null
      ? null
      : DateTime.parse(json['birthday'] as String),
  birthdayHasYear: json['birthdayHasYear'] as bool? ?? true,
  anniversary: json['anniversary'] == null
      ? null
      : DateTime.parse(json['anniversary'] as String),
  anniversaryHasYear: json['anniversaryHasYear'] as bool? ?? true,
  photoBase64: json['photoBase64'] as String?,
);

Map<String, dynamic> _$ContactToJson(_Contact instance) => <String, dynamic>{
  'id': instance.id,
  'emails': instance.emails,
  'name': instance.name,
  'nickname': instance.nickname,
  'phone': instance.phone,
  'address': instance.address,
  'gender': instance.gender,
  'birthday': instance.birthday?.toIso8601String(),
  'birthdayHasYear': instance.birthdayHasYear,
  'anniversary': instance.anniversary?.toIso8601String(),
  'anniversaryHasYear': instance.anniversaryHasYear,
  'photoBase64': instance.photoBase64,
};

_AddressBook _$AddressBookFromJson(Map<String, dynamic> json) => _AddressBook(
  entries:
      (json['entries'] as List<dynamic>?)
          ?.map((e) => Contact.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Contact>[],
  groups:
      (json['groups'] as List<dynamic>?)
          ?.map((e) => ContactGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ContactGroup>[],
);

Map<String, dynamic> _$AddressBookToJson(_AddressBook instance) =>
    <String, dynamic>{
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'groups': instance.groups.map((e) => e.toJson()).toList(),
    };

_ContactGroup _$ContactGroupFromJson(
  Map<String, dynamic> json,
) => _ContactGroup(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  entryIds:
      (json['entryIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  memberEmails:
      (json['memberEmails'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const <String, List<String>>{},
);

Map<String, dynamic> _$ContactGroupToJson(_ContactGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'entryIds': instance.entryIds,
      'memberEmails': instance.memberEmails,
    };

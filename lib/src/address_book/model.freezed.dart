// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Contact {

 String get id; List<String> get emails; String? get name; String? get nickname; String? get phone; String? get address; String? get gender; DateTime? get birthday; bool get birthdayHasYear; DateTime? get anniversary; bool get anniversaryHasYear; String? get photoBase64;
/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCopyWith<Contact> get copyWith => _$ContactCopyWithImpl<Contact>(this as Contact, _$identity);

  /// Serializes this Contact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Contact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Contact&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.emails, _this.emails)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nickname, _this.nickname) || other.nickname == _this.nickname)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthday, _this.birthday) || other.birthday == _this.birthday)&&(identical(other.birthdayHasYear, _this.birthdayHasYear) || other.birthdayHasYear == _this.birthdayHasYear)&&(identical(other.anniversary, _this.anniversary) || other.anniversary == _this.anniversary)&&(identical(other.anniversaryHasYear, _this.anniversaryHasYear) || other.anniversaryHasYear == _this.anniversaryHasYear)&&(identical(other.photoBase64, _this.photoBase64) || other.photoBase64 == _this.photoBase64));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Contact;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.emails),_this.name,_this.nickname,_this.phone,_this.address,_this.gender,_this.birthday,_this.birthdayHasYear,_this.anniversary,_this.anniversaryHasYear,_this.photoBase64);
}

@override
String toString() {
  final _this = this as Contact;
  return 'Contact(id: ${_this.id}, emails: ${_this.emails}, name: ${_this.name}, nickname: ${_this.nickname}, phone: ${_this.phone}, address: ${_this.address}, gender: ${_this.gender}, birthday: ${_this.birthday}, birthdayHasYear: ${_this.birthdayHasYear}, anniversary: ${_this.anniversary}, anniversaryHasYear: ${_this.anniversaryHasYear}, photoBase64: ${_this.photoBase64})';
}


}

/// @nodoc
abstract mixin class $ContactCopyWith<$Res>  {
  factory $ContactCopyWith(Contact value, $Res Function(Contact) _then) = _$ContactCopyWithImpl;
@useResult
$Res call({
 String id, List<String> emails, String? name, String? nickname, String? phone, String? address, String? gender, DateTime? birthday, bool birthdayHasYear, DateTime? anniversary, bool anniversaryHasYear, String? photoBase64
});




}
/// @nodoc
class _$ContactCopyWithImpl<$Res>
    implements $ContactCopyWith<$Res> {
  _$ContactCopyWithImpl(this._self, this._then);

  final Contact _self;
  final $Res Function(Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? emails = null,Object? name = freezed,Object? nickname = freezed,Object? phone = freezed,Object? address = freezed,Object? gender = freezed,Object? birthday = freezed,Object? birthdayHasYear = null,Object? anniversary = freezed,Object? anniversaryHasYear = null,Object? photoBase64 = freezed,}) {
  return _then(Contact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,emails: null == emails ? _self.emails : emails // ignore: cast_nullable_to_non_nullable
as List<String>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,birthdayHasYear: null == birthdayHasYear ? _self.birthdayHasYear : birthdayHasYear // ignore: cast_nullable_to_non_nullable
as bool,anniversary: freezed == anniversary ? _self.anniversary : anniversary // ignore: cast_nullable_to_non_nullable
as DateTime?,anniversaryHasYear: null == anniversaryHasYear ? _self.anniversaryHasYear : anniversaryHasYear // ignore: cast_nullable_to_non_nullable
as bool,photoBase64: freezed == photoBase64 ? _self.photoBase64 : photoBase64 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Contact].
extension ContactPatterns on Contact {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Contact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Contact value)  $default,){
final _that = this;
switch (_that) {
case _Contact():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Contact value)?  $default,){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  List<String> emails,  String? name,  String? nickname,  String? phone,  String? address,  String? gender,  DateTime? birthday,  bool birthdayHasYear,  DateTime? anniversary,  bool anniversaryHasYear,  String? photoBase64)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.id,_that.emails,_that.name,_that.nickname,_that.phone,_that.address,_that.gender,_that.birthday,_that.birthdayHasYear,_that.anniversary,_that.anniversaryHasYear,_that.photoBase64);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  List<String> emails,  String? name,  String? nickname,  String? phone,  String? address,  String? gender,  DateTime? birthday,  bool birthdayHasYear,  DateTime? anniversary,  bool anniversaryHasYear,  String? photoBase64)  $default,) {final _that = this;
switch (_that) {
case _Contact():
return $default(_that.id,_that.emails,_that.name,_that.nickname,_that.phone,_that.address,_that.gender,_that.birthday,_that.birthdayHasYear,_that.anniversary,_that.anniversaryHasYear,_that.photoBase64);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  List<String> emails,  String? name,  String? nickname,  String? phone,  String? address,  String? gender,  DateTime? birthday,  bool birthdayHasYear,  DateTime? anniversary,  bool anniversaryHasYear,  String? photoBase64)?  $default,) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.id,_that.emails,_that.name,_that.nickname,_that.phone,_that.address,_that.gender,_that.birthday,_that.birthdayHasYear,_that.anniversary,_that.anniversaryHasYear,_that.photoBase64);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Contact extends Contact {
  const _Contact({required this.id, required  List<String> emails, this.name, this.nickname, this.phone, this.address, this.gender, this.birthday, this.birthdayHasYear = true, this.anniversary, this.anniversaryHasYear = true, this.photoBase64}): _emails = emails,super._();
  factory _Contact.fromJson(Map<String, dynamic> json) => _$ContactFromJson(json);

@override final  String id;
 final  List<String> _emails;
@override List<String> get emails {
  if (_emails is EqualUnmodifiableListView) return _emails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_emails);
}

@override final  String? name;
@override final  String? nickname;
@override final  String? phone;
@override final  String? address;
@override final  String? gender;
@override final  DateTime? birthday;
@override@JsonKey() final  bool birthdayHasYear;
@override final  DateTime? anniversary;
@override@JsonKey() final  bool anniversaryHasYear;
@override final  String? photoBase64;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactCopyWith<_Contact> get copyWith => __$ContactCopyWithImpl<_Contact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Contact&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.emails, _emails)&&(identical(other.name, name) || other.name == name)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthday, birthday) || other.birthday == birthday)&&(identical(other.birthdayHasYear, birthdayHasYear) || other.birthdayHasYear == birthdayHasYear)&&(identical(other.anniversary, anniversary) || other.anniversary == anniversary)&&(identical(other.anniversaryHasYear, anniversaryHasYear) || other.anniversaryHasYear == anniversaryHasYear)&&(identical(other.photoBase64, photoBase64) || other.photoBase64 == photoBase64));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_emails),name,nickname,phone,address,gender,birthday,birthdayHasYear,anniversary,anniversaryHasYear,photoBase64);
}

@override
String toString() {
    return 'Contact(id: $id, emails: $emails, name: $name, nickname: $nickname, phone: $phone, address: $address, gender: $gender, birthday: $birthday, birthdayHasYear: $birthdayHasYear, anniversary: $anniversary, anniversaryHasYear: $anniversaryHasYear, photoBase64: $photoBase64)';
}


}

/// @nodoc
abstract mixin class _$ContactCopyWith<$Res> implements $ContactCopyWith<$Res> {
  factory _$ContactCopyWith(_Contact value, $Res Function(_Contact) _then) = __$ContactCopyWithImpl;
@override @useResult
$Res call({
 String id, List<String> emails, String? name, String? nickname, String? phone, String? address, String? gender, DateTime? birthday, bool birthdayHasYear, DateTime? anniversary, bool anniversaryHasYear, String? photoBase64
});




}
/// @nodoc
class __$ContactCopyWithImpl<$Res>
    implements _$ContactCopyWith<$Res> {
  __$ContactCopyWithImpl(this._self, this._then);

  final _Contact _self;
  final $Res Function(_Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? emails = null,Object? name = freezed,Object? nickname = freezed,Object? phone = freezed,Object? address = freezed,Object? gender = freezed,Object? birthday = freezed,Object? birthdayHasYear = null,Object? anniversary = freezed,Object? anniversaryHasYear = null,Object? photoBase64 = freezed,}) {
  return _then(_Contact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,emails: null == emails ? _self._emails : emails // ignore: cast_nullable_to_non_nullable
as List<String>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,birthdayHasYear: null == birthdayHasYear ? _self.birthdayHasYear : birthdayHasYear // ignore: cast_nullable_to_non_nullable
as bool,anniversary: freezed == anniversary ? _self.anniversary : anniversary // ignore: cast_nullable_to_non_nullable
as DateTime?,anniversaryHasYear: null == anniversaryHasYear ? _self.anniversaryHasYear : anniversaryHasYear // ignore: cast_nullable_to_non_nullable
as bool,photoBase64: freezed == photoBase64 ? _self.photoBase64 : photoBase64 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AddressBook {

 List<Contact> get entries; List<ContactGroup> get groups;
/// Create a copy of AddressBook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressBookCopyWith<AddressBook> get copyWith => _$AddressBookCopyWithImpl<AddressBook>(this as AddressBook, _$identity);

  /// Serializes this AddressBook to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddressBook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressBook&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.groups, _this.groups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddressBook;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.groups));
}

@override
String toString() {
  final _this = this as AddressBook;
  return 'AddressBook(entries: ${_this.entries}, groups: ${_this.groups})';
}


}

/// @nodoc
abstract mixin class $AddressBookCopyWith<$Res>  {
  factory $AddressBookCopyWith(AddressBook value, $Res Function(AddressBook) _then) = _$AddressBookCopyWithImpl;
@useResult
$Res call({
 List<Contact> entries, List<ContactGroup> groups
});




}
/// @nodoc
class _$AddressBookCopyWithImpl<$Res>
    implements $AddressBookCopyWith<$Res> {
  _$AddressBookCopyWithImpl(this._self, this._then);

  final AddressBook _self;
  final $Res Function(AddressBook) _then;

/// Create a copy of AddressBook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? groups = null,}) {
  return _then(AddressBook(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<Contact>,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<ContactGroup>,
  ));
}

}


/// Adds pattern-matching-related methods to [AddressBook].
extension AddressBookPatterns on AddressBook {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddressBook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddressBook() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddressBook value)  $default,){
final _that = this;
switch (_that) {
case _AddressBook():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddressBook value)?  $default,){
final _that = this;
switch (_that) {
case _AddressBook() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Contact> entries,  List<ContactGroup> groups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddressBook() when $default != null:
return $default(_that.entries,_that.groups);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Contact> entries,  List<ContactGroup> groups)  $default,) {final _that = this;
switch (_that) {
case _AddressBook():
return $default(_that.entries,_that.groups);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Contact> entries,  List<ContactGroup> groups)?  $default,) {final _that = this;
switch (_that) {
case _AddressBook() when $default != null:
return $default(_that.entries,_that.groups);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AddressBook extends AddressBook {
  const _AddressBook({ List<Contact> entries = const <Contact>[],  List<ContactGroup> groups = const <ContactGroup>[]}): _entries = entries,_groups = groups,super._();
  factory _AddressBook.fromJson(Map<String, dynamic> json) => _$AddressBookFromJson(json);

 final  List<Contact> _entries;
@override@JsonKey() List<Contact> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  List<ContactGroup> _groups;
@override@JsonKey() List<ContactGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}


/// Create a copy of AddressBook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressBookCopyWith<_AddressBook> get copyWith => __$AddressBookCopyWithImpl<_AddressBook>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddressBookToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddressBook&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.groups, _groups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_groups));
}

@override
String toString() {
    return 'AddressBook(entries: $entries, groups: $groups)';
}


}

/// @nodoc
abstract mixin class _$AddressBookCopyWith<$Res> implements $AddressBookCopyWith<$Res> {
  factory _$AddressBookCopyWith(_AddressBook value, $Res Function(_AddressBook) _then) = __$AddressBookCopyWithImpl;
@override @useResult
$Res call({
 List<Contact> entries, List<ContactGroup> groups
});




}
/// @nodoc
class __$AddressBookCopyWithImpl<$Res>
    implements _$AddressBookCopyWith<$Res> {
  __$AddressBookCopyWithImpl(this._self, this._then);

  final _AddressBook _self;
  final $Res Function(_AddressBook) _then;

/// Create a copy of AddressBook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? groups = null,}) {
  return _then(_AddressBook(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<Contact>,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<ContactGroup>,
  ));
}


}


/// @nodoc
mixin _$ContactGroup {

 String get id; String get name; String? get description; List<String> get entryIds; Map<String, List<String>> get memberEmails;
/// Create a copy of ContactGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactGroupCopyWith<ContactGroup> get copyWith => _$ContactGroupCopyWithImpl<ContactGroup>(this as ContactGroup, _$identity);

  /// Serializes this ContactGroup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.entryIds, _this.entryIds)&&const DeepCollectionEquality().equals(other.memberEmails, _this.memberEmails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactGroup;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,const DeepCollectionEquality().hash(_this.entryIds),const DeepCollectionEquality().hash(_this.memberEmails));
}

@override
String toString() {
  final _this = this as ContactGroup;
  return 'ContactGroup(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, entryIds: ${_this.entryIds}, memberEmails: ${_this.memberEmails})';
}


}

/// @nodoc
abstract mixin class $ContactGroupCopyWith<$Res>  {
  factory $ContactGroupCopyWith(ContactGroup value, $Res Function(ContactGroup) _then) = _$ContactGroupCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, List<String> entryIds, Map<String, List<String>> memberEmails
});




}
/// @nodoc
class _$ContactGroupCopyWithImpl<$Res>
    implements $ContactGroupCopyWith<$Res> {
  _$ContactGroupCopyWithImpl(this._self, this._then);

  final ContactGroup _self;
  final $Res Function(ContactGroup) _then;

/// Create a copy of ContactGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? entryIds = null,Object? memberEmails = null,}) {
  return _then(ContactGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,entryIds: null == entryIds ? _self.entryIds : entryIds // ignore: cast_nullable_to_non_nullable
as List<String>,memberEmails: null == memberEmails ? _self.memberEmails : memberEmails // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactGroup].
extension ContactGroupPatterns on ContactGroup {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactGroup() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactGroup value)  $default,){
final _that = this;
switch (_that) {
case _ContactGroup():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactGroup value)?  $default,){
final _that = this;
switch (_that) {
case _ContactGroup() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  List<String> entryIds,  Map<String, List<String>> memberEmails)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactGroup() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.entryIds,_that.memberEmails);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  List<String> entryIds,  Map<String, List<String>> memberEmails)  $default,) {final _that = this;
switch (_that) {
case _ContactGroup():
return $default(_that.id,_that.name,_that.description,_that.entryIds,_that.memberEmails);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  List<String> entryIds,  Map<String, List<String>> memberEmails)?  $default,) {final _that = this;
switch (_that) {
case _ContactGroup() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.entryIds,_that.memberEmails);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactGroup extends ContactGroup {
  const _ContactGroup({required this.id, required this.name, this.description,  List<String> entryIds = const <String>[],  Map<String, List<String>> memberEmails = const <String, List<String>>{}}): _entryIds = entryIds,_memberEmails = memberEmails,super._();
  factory _ContactGroup.fromJson(Map<String, dynamic> json) => _$ContactGroupFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
 final  List<String> _entryIds;
@override@JsonKey() List<String> get entryIds {
  if (_entryIds is EqualUnmodifiableListView) return _entryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entryIds);
}

 final  Map<String, List<String>> _memberEmails;
@override@JsonKey() Map<String, List<String>> get memberEmails {
  if (_memberEmails is EqualUnmodifiableMapView) return _memberEmails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_memberEmails);
}


/// Create a copy of ContactGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactGroupCopyWith<_ContactGroup> get copyWith => __$ContactGroupCopyWithImpl<_ContactGroup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactGroupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.entryIds, _entryIds)&&const DeepCollectionEquality().equals(other.memberEmails, _memberEmails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,const DeepCollectionEquality().hash(_entryIds),const DeepCollectionEquality().hash(_memberEmails));
}

@override
String toString() {
    return 'ContactGroup(id: $id, name: $name, description: $description, entryIds: $entryIds, memberEmails: $memberEmails)';
}


}

/// @nodoc
abstract mixin class _$ContactGroupCopyWith<$Res> implements $ContactGroupCopyWith<$Res> {
  factory _$ContactGroupCopyWith(_ContactGroup value, $Res Function(_ContactGroup) _then) = __$ContactGroupCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, List<String> entryIds, Map<String, List<String>> memberEmails
});




}
/// @nodoc
class __$ContactGroupCopyWithImpl<$Res>
    implements _$ContactGroupCopyWith<$Res> {
  __$ContactGroupCopyWithImpl(this._self, this._then);

  final _ContactGroup _self;
  final $Res Function(_ContactGroup) _then;

/// Create a copy of ContactGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? entryIds = null,Object? memberEmails = null,}) {
  return _then(_ContactGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,entryIds: null == entryIds ? _self._entryIds : entryIds // ignore: cast_nullable_to_non_nullable
as List<String>,memberEmails: null == memberEmails ? _self._memberEmails : memberEmails // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}


}

// dart format on

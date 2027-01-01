// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the address book state

@ProviderFor(AddressBookNotifier)
final addressBookProvider = AddressBookNotifierProvider._();

/// Manages the address book state
final class AddressBookNotifierProvider
    extends $NotifierProvider<AddressBookNotifier, AddressBook> {
  /// Manages the address book state
  AddressBookNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addressBookProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addressBookNotifierHash();

  @$internal
  @override
  AddressBookNotifier create() => AddressBookNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddressBook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddressBook>(value),
    );
  }
}

String _$addressBookNotifierHash() =>
    r'066125b9f111217f201f0fe9ad8f44866984a45f';

/// Manages the address book state

abstract class _$AddressBookNotifier extends $Notifier<AddressBook> {
  AddressBook build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddressBook, AddressBook>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddressBook, AddressBook>,
              AddressBook,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

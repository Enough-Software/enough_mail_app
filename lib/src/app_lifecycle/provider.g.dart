// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Allows to retrieve the current (filtered) app life cycle

@ProviderFor(AppLifecycle)
final appLifecycleProvider = AppLifecycleProvider._();

/// Allows to retrieve the current (filtered) app life cycle
final class AppLifecycleProvider
    extends $NotifierProvider<AppLifecycle, AppLifecycleState> {
  /// Allows to retrieve the current (filtered) app life cycle
  AppLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLifecycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLifecycleHash();

  @$internal
  @override
  AppLifecycle create() => AppLifecycle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLifecycleState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLifecycleState>(value),
    );
  }
}

String _$appLifecycleHash() => r'1a695a26a70dd1d815c73f9281063bc8b7ee98f1';

/// Allows to retrieve the current (filtered) app life cycle

abstract class _$AppLifecycle extends $Notifier<AppLifecycleState> {
  AppLifecycleState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLifecycleState, AppLifecycleState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLifecycleState, AppLifecycleState>,
              AppLifecycleState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Easy access to be notified when the app is resumed

@ProviderFor(appIsResumed)
final appIsResumedProvider = AppIsResumedProvider._();

/// Easy access to be notified when the app is resumed

final class AppIsResumedProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Easy access to be notified when the app is resumed
  AppIsResumedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appIsResumedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appIsResumedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return appIsResumed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$appIsResumedHash() => r'8a75af6a846006a44db1d3f49ea2365a79fb21cd';

/// Easy access to be notified when the app is put to the background

@ProviderFor(appIsInactivated)
final appIsInactivatedProvider = AppIsInactivatedProvider._();

/// Easy access to be notified when the app is put to the background

final class AppIsInactivatedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Easy access to be notified when the app is put to the background
  AppIsInactivatedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appIsInactivatedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appIsInactivatedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return appIsInactivated(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$appIsInactivatedHash() => r'14affc22a0405bcbf1d58ed3fb65f9d23510c65b';

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Registers the background service to check for emails regularly

@ProviderFor(Background)
final backgroundProvider = BackgroundProvider._();

/// Registers the background service to check for emails regularly
final class BackgroundProvider
    extends $AsyncNotifierProvider<Background, void> {
  /// Registers the background service to check for emails regularly
  BackgroundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundHash();

  @$internal
  @override
  Background create() => Background();
}

String _$backgroundHash() => r'49ba163c56616e7b221a42269ac0e7e63a1ecbce';

/// Registers the background service to check for emails regularly

abstract class _$Background extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

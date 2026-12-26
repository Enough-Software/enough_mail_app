// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Handles incoming shares

@ProviderFor(IncomingShare)
final incomingShareProvider = IncomingShareProvider._();

/// Handles incoming shares
final class IncomingShareProvider
    extends $AsyncNotifierProvider<IncomingShare, void> {
  /// Handles incoming shares
  IncomingShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingShareProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingShareHash();

  @$internal
  @override
  IncomingShare create() => IncomingShare();
}

String _$incomingShareHash() => r'f91ba49fc5c8619ff8e211e4eb9eee603e5c3b0b';

/// Handles incoming shares

abstract class _$IncomingShare extends $AsyncNotifier<void> {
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

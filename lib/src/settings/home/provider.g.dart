// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SettingsUiElements)
final settingsUiElementsProvider = SettingsUiElementsProvider._();

final class SettingsUiElementsProvider
    extends $NotifierProvider<SettingsUiElements, void> {
  SettingsUiElementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsUiElementsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsUiElementsHash();

  @$internal
  @override
  SettingsUiElements create() => SettingsUiElements();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$settingsUiElementsHash() =>
    r'd014a01ef7bd886a52cc2e8408fd8bd0a2802ac2';

abstract class _$SettingsUiElements extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'steam_import_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SteamSettingsController)
final steamSettingsControllerProvider = SteamSettingsControllerProvider._();

final class SteamSettingsControllerProvider
    extends $AsyncNotifierProvider<SteamSettingsController, SteamSettings> {
  SteamSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'steamSettingsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$steamSettingsControllerHash();

  @$internal
  @override
  SteamSettingsController create() => SteamSettingsController();
}

String _$steamSettingsControllerHash() =>
    r'a69fd3e4831c8143a84367a3bbd307eefc4363d9';

abstract class _$SteamSettingsController extends $AsyncNotifier<SteamSettings> {
  FutureOr<SteamSettings> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SteamSettings>, SteamSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SteamSettings>, SteamSettings>,
              AsyncValue<SteamSettings>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The items of the inventory that Monn can track, from the most valuable, or
/// null without a username.

@ProviderFor(getSteamItems)
final getSteamItemsProvider = GetSteamItemsProvider._();

/// The items of the inventory that Monn can track, from the most valuable, or
/// null without a username.

final class GetSteamItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SteamItem>?>,
          List<SteamItem>?,
          FutureOr<List<SteamItem>?>
        >
    with $FutureModifier<List<SteamItem>?>, $FutureProvider<List<SteamItem>?> {
  /// The items of the inventory that Monn can track, from the most valuable, or
  /// null without a username.
  GetSteamItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'getSteamItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getSteamItemsHash();

  @$internal
  @override
  $FutureProviderElement<List<SteamItem>?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SteamItem>?> create(Ref ref) {
    return getSteamItems(ref);
  }
}

String _$getSteamItemsHash() => r'580dff456bc62c42336da35d4f738c4d53575aab';

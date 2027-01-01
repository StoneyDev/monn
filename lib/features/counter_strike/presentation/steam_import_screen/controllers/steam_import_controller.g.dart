// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'steam_import_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SteamProfileController)
final steamProfileControllerProvider = SteamProfileControllerProvider._();

final class SteamProfileControllerProvider
    extends $AsyncNotifierProvider<SteamProfileController, String> {
  SteamProfileControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'steamProfileControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$steamProfileControllerHash();

  @$internal
  @override
  SteamProfileController create() => SteamProfileController();
}

String _$steamProfileControllerHash() =>
    r'82dcdd01fad6ad14c1c9a35872c18d578d4d24fd';

abstract class _$SteamProfileController extends $AsyncNotifier<String> {
  FutureOr<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String>, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String>, String>,
              AsyncValue<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The items of the inventory that Monn can track, from the most valuable, or
/// null without a profile.

@ProviderFor(getSteamItems)
final getSteamItemsProvider = GetSteamItemsProvider._();

/// The items of the inventory that Monn can track, from the most valuable, or
/// null without a profile.

final class GetSteamItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SteamItem>?>,
          List<SteamItem>?,
          FutureOr<List<SteamItem>?>
        >
    with $FutureModifier<List<SteamItem>?>, $FutureProvider<List<SteamItem>?> {
  /// The items of the inventory that Monn can track, from the most valuable, or
  /// null without a profile.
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

String _$getSteamItemsHash() => r'875652c9e1153bc790e80b7376393b01eaf86e17';

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'steam_import_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SteamUsernameController)
final steamUsernameControllerProvider = SteamUsernameControllerProvider._();

final class SteamUsernameControllerProvider
    extends $AsyncNotifierProvider<SteamUsernameController, String> {
  SteamUsernameControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'steamUsernameControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$steamUsernameControllerHash();

  @$internal
  @override
  SteamUsernameController create() => SteamUsernameController();
}

String _$steamUsernameControllerHash() =>
    r'04e1433806582f2cbda51158c8eaeb7458e1eb54';

abstract class _$SteamUsernameController extends $AsyncNotifier<String> {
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

String _$getSteamItemsHash() => r'b7ff80c443511d3808e52186bdc33fffd7016443';

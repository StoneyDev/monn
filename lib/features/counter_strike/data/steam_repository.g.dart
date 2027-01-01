// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'steam_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(steamRepository)
final steamRepositoryProvider = SteamRepositoryProvider._();

final class SteamRepositoryProvider
    extends
        $FunctionalProvider<SteamRepository, SteamRepository, SteamRepository>
    with $Provider<SteamRepository> {
  SteamRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'steamRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$steamRepositoryHash();

  @$internal
  @override
  $ProviderElement<SteamRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SteamRepository create(Ref ref) {
    return steamRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SteamRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SteamRepository>(value),
    );
  }
}

String _$steamRepositoryHash() => r'd9107a7a7241b9d283100c8281e7ae0c182314cc';

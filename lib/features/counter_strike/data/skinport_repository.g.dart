// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skinport_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(skinportRepository)
final skinportRepositoryProvider = SkinportRepositoryProvider._();

final class SkinportRepositoryProvider
    extends
        $FunctionalProvider<
          SkinportRepository,
          SkinportRepository,
          SkinportRepository
        >
    with $Provider<SkinportRepository> {
  SkinportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'skinportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skinportRepositoryHash();

  @$internal
  @override
  $ProviderElement<SkinportRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SkinportRepository create(Ref ref) {
    return skinportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SkinportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SkinportRepository>(value),
    );
  }
}

String _$skinportRepositoryHash() =>
    r'fd35025c825ab4684fe1eb92ff00e80a3d089976';

@ProviderFor(refreshCounterStrikePrices)
final refreshCounterStrikePricesProvider =
    RefreshCounterStrikePricesProvider._();

final class RefreshCounterStrikePricesProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  RefreshCounterStrikePricesProvider._()
    : super(
        from: null,
        argument: null,
        retry: neverRetry,
        name: r'refreshCounterStrikePricesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshCounterStrikePricesHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return refreshCounterStrikePrices(ref);
  }
}

String _$refreshCounterStrikePricesHash() =>
    r'a16a91c3d5b228c2a3f0e4dce57710f2e3fc1959';

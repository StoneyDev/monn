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
    r'fe73285d77cb92d77a8f1ad54a9c04535a4ffa74';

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
    r'ab7f218faaa5f1db1f239d645343b26aa6724649';

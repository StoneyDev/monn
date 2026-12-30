// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_strike_catalog_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(counterStrikeCatalogRepository)
final counterStrikeCatalogRepositoryProvider =
    CounterStrikeCatalogRepositoryProvider._();

final class CounterStrikeCatalogRepositoryProvider
    extends
        $FunctionalProvider<
          CounterStrikeCatalogRepository,
          CounterStrikeCatalogRepository,
          CounterStrikeCatalogRepository
        >
    with $Provider<CounterStrikeCatalogRepository> {
  CounterStrikeCatalogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'counterStrikeCatalogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$counterStrikeCatalogRepositoryHash();

  @$internal
  @override
  $ProviderElement<CounterStrikeCatalogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CounterStrikeCatalogRepository create(Ref ref) {
    return counterStrikeCatalogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CounterStrikeCatalogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CounterStrikeCatalogRepository>(
        value,
      ),
    );
  }
}

String _$counterStrikeCatalogRepositoryHash() =>
    r'fc56377106933383f2eb73054a6c54b2eee85057';

@ProviderFor(getCounterStrikeCatalog)
final getCounterStrikeCatalogProvider = GetCounterStrikeCatalogProvider._();

final class GetCounterStrikeCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CounterStrikeItem>>,
          List<CounterStrikeItem>,
          FutureOr<List<CounterStrikeItem>>
        >
    with
        $FutureModifier<List<CounterStrikeItem>>,
        $FutureProvider<List<CounterStrikeItem>> {
  GetCounterStrikeCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getCounterStrikeCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getCounterStrikeCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<CounterStrikeItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CounterStrikeItem>> create(Ref ref) {
    return getCounterStrikeCatalog(ref);
  }
}

String _$getCounterStrikeCatalogHash() =>
    r'22cb706f70452f4950bc7223c628f1c662e17385';

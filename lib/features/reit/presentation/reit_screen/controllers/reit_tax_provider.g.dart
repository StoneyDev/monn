// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reit_tax_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reitTaxCalculation)
final reitTaxCalculationProvider = ReitTaxCalculationProvider._();

final class ReitTaxCalculationProvider
    extends
        $FunctionalProvider<
          ({double dividends, double netAfterTax}),
          ({double dividends, double netAfterTax}),
          ({double dividends, double netAfterTax})
        >
    with $Provider<({double dividends, double netAfterTax})> {
  ReitTaxCalculationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reitTaxCalculationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reitTaxCalculationHash();

  @$internal
  @override
  $ProviderElement<({double dividends, double netAfterTax})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({double dividends, double netAfterTax}) create(Ref ref) {
    return reitTaxCalculation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({double dividends, double netAfterTax}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({double dividends, double netAfterTax})>(value),
    );
  }
}

String _$reitTaxCalculationHash() =>
    r'1675a13967128c5af687a770cf2c98763caf95ff';

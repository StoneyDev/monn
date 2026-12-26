import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monn/features/freelance/domain/freelance_calculator.dart';

part 'reit_tax_calculator.freezed.dart';

class ReitTaxCalculator {
  const ReitTaxCalculator._();

  // SCPI rents are taxed as rental income: the CSG rate stays at 9.2% in 2026,
  // plus 0.5% CRDS and 7.5% solidarity levy. The 18.6% rate only applies to
  // PEA, dividends and capital gains on securities.
  // Source: https://www.impots.gouv.fr/www2/fichiers/documentation/brochure/ir_2026/pdf_som/nouveautes.pdf
  static const double socialChargesRate = 0.172;

  /// Calculate SCPI taxes based on freelance income and SCPI dividends
  /// Uses the marginal method: calculates the additional tax from SCPI income
  static ReitTaxResult calculate({
    required double freelanceAnnualRevenue,
    required double reitDividends,
  }) {
    // Freelance net imposable (after 34% abatement)
    final freelanceNetImposable = FreelanceCalculator.calculateNetImposable(
      freelanceAnnualRevenue,
    );

    // SCPI dividends are added directly (no abatement in régime réel)
    final totalNetImposable = freelanceNetImposable + reitDividends;

    // Calculate income tax with and without SCPI
    final incomeTaxWithoutReit = FreelanceCalculator.calculateIncomeTax(
      freelanceNetImposable,
    );
    final incomeTaxWithReit = FreelanceCalculator.calculateIncomeTax(
      totalNetImposable,
    );

    // Marginal income tax on SCPI dividends
    final reitIncomeTax = incomeTaxWithReit - incomeTaxWithoutReit;

    // Social charges on SCPI dividends
    final reitSocialCharges = reitDividends * socialChargesRate;

    // Total tax on SCPI
    final reitTotalTax = reitIncomeTax + reitSocialCharges;

    // Net after tax
    final reitNetAfterTax = reitDividends - reitTotalTax;

    return ReitTaxResult(
      reitDividends: reitDividends,
      reitIncomeTax: reitIncomeTax,
      reitSocialCharges: reitSocialCharges,
      reitTotalTax: reitTotalTax,
      reitNetAfterTax: reitNetAfterTax,
    );
  }
}

@freezed
abstract class ReitTaxResult with _$ReitTaxResult {
  const factory ReitTaxResult({
    required double reitDividends,
    required double reitIncomeTax,
    required double reitSocialCharges,
    required double reitTotalTax,
    required double reitNetAfterTax,
  }) = _ReitTaxResult;
}

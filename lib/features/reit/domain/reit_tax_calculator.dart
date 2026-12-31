import 'package:monn/features/freelance/domain/freelance_calculator.dart';

class ReitTaxCalculator {
  const ReitTaxCalculator._();

  // SCPI rents are taxed as rental income: the CSG rate stays at 9.2% in 2026,
  // plus 0.5% CRDS and 7.5% solidarity levy. The 18.6% rate only applies to
  // PEA, dividends and capital gains on securities.
  // Source: https://www.impots.gouv.fr/www2/fichiers/documentation/brochure/ir_2026/pdf_som/nouveautes.pdf
  static const double socialChargesRate = 0.172;

  // Marginal method: only the income tax added on top of the freelance income.
  static double calculateNetAfterTax({
    required double freelanceAnnualRevenue,
    required double reitDividends,
  }) {
    final freelanceNetImposable = FreelanceCalculator.calculateNetImposable(
      freelanceAnnualRevenue,
    );
    final incomeTax =
        FreelanceCalculator.calculateIncomeTax(
          freelanceNetImposable + reitDividends,
        ) -
        FreelanceCalculator.calculateIncomeTax(freelanceNetImposable);

    return reitDividends * (1 - socialChargesRate) - incomeTax;
  }
}

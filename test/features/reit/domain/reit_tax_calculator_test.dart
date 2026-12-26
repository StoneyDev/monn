import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/reit/domain/reit_tax_calculator.dart';

void main() {
  group('ReitTaxCalculator', () {
    group('calculate', () {
      group('edge cases', () {
        test('should handle zero freelance revenue', () {
          // Arrange
          const freelanceRevenue = 0.0;
          const reitDividends = 1000.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitDividends, 1000);
          expect(result.reitSocialCharges, closeTo(172, 0.01));
          expect(result.reitIncomeTax, 0);
          expect(result.reitTotalTax, closeTo(172, 0.01));
          expect(result.reitNetAfterTax, closeTo(828, 0.01));
        });

        test('should handle zero REIT dividends', () {
          // Arrange
          const freelanceRevenue = 50000.0;
          const reitDividends = 0.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitDividends, 0);
          expect(result.reitSocialCharges, 0);
          expect(result.reitIncomeTax, 0);
          expect(result.reitTotalTax, 0);
          expect(result.reitNetAfterTax, 0);
        });

        test('should handle zero for both inputs', () {
          // Arrange
          const freelanceRevenue = 0.0;
          const reitDividends = 0.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitDividends, 0);
          expect(result.reitTotalTax, 0);
        });
      });

      group('freelance abatement', () {
        test('should apply 34% abatement to freelance revenue', () {
          // Arrange
          // 120000 * (1 - 0.34) = 79200 net imposable freelance (30% bracket)
          // Without the abatement, 120000 would be in the 41% bracket
          const freelanceRevenue = 120000.0;
          const reitDividends = 1000.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitIncomeTax, closeTo(300, 0.01));
        });
      });

      group('social charges', () {
        test('should apply 17.2% social charges on REIT dividends', () {
          // Arrange
          const freelanceRevenue = 50000.0;
          const reitDividends = 10000.0;
          const expectedSocialCharges = 1720.0; // 10000 * 0.172

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(
            result.reitSocialCharges,
            closeTo(expectedSocialCharges, 0.01),
          );
        });
      });

      group('marginal taxation', () {
        test('should calculate marginal income tax on REIT dividends', () {
          // Arrange
          // Freelance: 60000 * 0.66 = 39600 net imposable
          // With REIT 5000: 44600 total net imposable
          // Both in 30% bracket, so REIT is taxed at 30%
          const freelanceRevenue = 60000.0;
          const reitDividends = 5000.0;
          const expectedIncomeTax = 1500.0; // 5000 * 0.30

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitIncomeTax, closeTo(expectedIncomeTax, 50));
        });

        test('should handle bracket crossing correctly', () {
          // Arrange
          // Freelance: 100000 * 0.66 = 66000 + REIT 20000 = 86000
          // 18577 in the 30% bracket (up to 84577) and 1423 in the 41% bracket
          const freelanceRevenue = 100000.0;
          const reitDividends = 20000.0;
          const expectedIncomeTax = 18577 * 0.30 + 1423 * 0.41;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitIncomeTax, closeTo(expectedIncomeTax, 0.01));
        });
      });

      group('total tax calculation', () {
        test('should sum income tax and social charges', () {
          // Arrange
          const freelanceRevenue = 60000.0;
          const reitDividends = 10000.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          final expectedTotal = result.reitIncomeTax + result.reitSocialCharges;
          expect(result.reitTotalTax, closeTo(expectedTotal, 0.01));
        });
      });

      group('net after tax', () {
        test('should calculate net after tax correctly', () {
          // Arrange
          const freelanceRevenue = 60000.0;
          const reitDividends = 10000.0;

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          final expectedNet = result.reitDividends - result.reitTotalTax;
          expect(result.reitNetAfterTax, closeTo(expectedNet, 0.01));
        });
      });

      group('realistic scenarios', () {
        test('low income freelance with small REIT investment', () {
          // Arrange
          // 30000 * 0.66 = 19800 + 500 = 20300 (11% bracket)
          const freelanceRevenue = 30000.0;
          const reitDividends = 500.0;
          const expectedSocialCharges = 86.0; // 500 * 0.172

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitSocialCharges, closeTo(expectedSocialCharges, 0.5));
          expect(result.reitNetAfterTax, greaterThan(0));
        });

        test('medium income with moderate REIT dividends', () {
          // Arrange
          // 70000 * 0.66 = 46200 + 3000 = 49200 (30% bracket)
          const freelanceRevenue = 70000.0;
          const reitDividends = 3000.0;
          const expectedSocialCharges = 516.0; // 3000 * 0.172

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitSocialCharges, closeTo(expectedSocialCharges, 0.5));
        });

        test('high income with significant REIT dividends', () {
          // Arrange
          // 150000 * 0.66 = 99000 + 20000 = 119000 (41% bracket)
          const freelanceRevenue = 150000.0;
          const reitDividends = 20000.0;
          const expectedSocialCharges = 3440.0; // 20000 * 0.172

          // Act
          final result = ReitTaxCalculator.calculate(
            freelanceAnnualRevenue: freelanceRevenue,
            reitDividends: reitDividends,
          );

          // Assert
          expect(result.reitSocialCharges, closeTo(expectedSocialCharges, 0.5));
        });
      });
    });

    group('ReitTaxResult', () {
      test('should create result with all required fields', () {
        // Arrange
        const reitDividends = 10000.0;
        const reitIncomeTax = 3000.0;
        const reitSocialCharges = 1720.0;
        const reitTotalTax = 4720.0;
        const reitNetAfterTax = 5280.0;

        // Act
        const result = ReitTaxResult(
          reitDividends: reitDividends,
          reitIncomeTax: reitIncomeTax,
          reitSocialCharges: reitSocialCharges,
          reitTotalTax: reitTotalTax,
          reitNetAfterTax: reitNetAfterTax,
        );

        // Assert
        expect(result.reitDividends, reitDividends);
        expect(result.reitIncomeTax, reitIncomeTax);
        expect(result.reitSocialCharges, reitSocialCharges);
        expect(result.reitTotalTax, reitTotalTax);
        expect(result.reitNetAfterTax, reitNetAfterTax);
      });

      test('should support equality comparison', () {
        // Arrange
        const result1 = ReitTaxResult(
          reitDividends: 1000,
          reitIncomeTax: 300,
          reitSocialCharges: 172,
          reitTotalTax: 472,
          reitNetAfterTax: 528,
        );

        const result2 = ReitTaxResult(
          reitDividends: 1000,
          reitIncomeTax: 300,
          reitSocialCharges: 172,
          reitTotalTax: 472,
          reitNetAfterTax: 528,
        );

        // Act & Assert
        expect(result1, result2);
      });
    });

    group('constants', () {
      test('social charges rate should be 17.2%', () {
        // Arrange
        const expectedRate = 0.172;

        // Act
        const rate = ReitTaxCalculator.socialChargesRate;

        // Assert
        expect(rate, expectedRate);
      });
    });
  });
}

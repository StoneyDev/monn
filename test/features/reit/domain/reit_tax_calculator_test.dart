import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/reit/domain/reit_tax_calculator.dart';

void main() {
  group('calculateNetAfterTax', () {
    test('should only deduct social charges when income is not taxable', () {
      // Act
      final net = ReitTaxCalculator.calculateNetAfterTax(
        freelanceAnnualRevenue: 0,
        reitDividends: 1000,
      );

      // Assert
      expect(net, closeTo(828, 0.01));
    });

    test('should tax each part at its rate when crossing a bracket', () {
      // Arrange
      // 100000 * 0.66 + 20000 = 86000: 18577 at 30% and 1423 at 41%
      const incomeTax = 18577 * 0.30 + 1423 * 0.41;

      // Act
      final net = ReitTaxCalculator.calculateNetAfterTax(
        freelanceAnnualRevenue: 100000,
        reitDividends: 20000,
      );

      // Assert
      expect(net, closeTo(20000 * (1 - 0.172) - incomeTax, 0.01));
    });
  });
}

import 'package:collection/collection.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/shared/local/database.dart';

enum CounterStrikeSort {
  currentValue,
  purchaseValue,
  gain,
  priceTrend,
  demand,
  boughtAt,
  incomplete;

  /// Highest first. Entries without the sorted value come last, by total value.
  List<CounterStrikeEntry> apply(List<CounterStrikeEntry> entries) => entries
      .where((entry) => this != incomplete || entry.isIncomplete)
      .sortedBy<num>((entry) => -entry.totalValue)
      .sortedBy<num>(
        (entry) =>
            -(switch (this) {
                  currentValue || incomplete => null,
                  purchaseValue => entry.totalPurchase,
                  gain => entry.totalGain,
                  priceTrend => entry.priceTrend,
                  demand => switch (entry.stockDays) {
                    final days? => -days,
                    null => null,
                  },
                  boughtAt => entry.boughtAt?.millisecondsSinceEpoch,
                } ??
                double.negativeInfinity),
      );
}

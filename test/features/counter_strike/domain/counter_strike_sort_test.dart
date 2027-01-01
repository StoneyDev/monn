import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_sort.dart';
import 'package:monn/shared/local/database.dart';

void main() {
  test('should_orderEntries_when_sorting', () {
    final entries = [
      _entry(
        'Cases',
        quantity: 10,
        value: 1,
        purchase: .5,
        year: 2024,
        weekSales: 900,
        monthSales: 3000,
        listings: 50000,
      ),
      _entry('Imported', value: 50),
      _entry('Knife', value: 160, purchase: 180, year: 2025),
      _entry('Rifle', value: 200, purchase: 150, year: 2023),
      _entry(
        'Imported knife',
        value: 300,
        weekSales: 9,
        monthSales: 42,
        listings: 20,
      ),
    ];

    final names = {
      for (final sort in CounterStrikeSort.values)
        sort: [for (final entry in sort.apply(entries)) entry.marketHashName],
    };

    expect(names, {
      CounterStrikeSort.currentValue: [
        'Imported knife',
        'Rifle',
        'Knife',
        'Imported',
        'Cases',
      ],
      CounterStrikeSort.purchaseValue: [
        'Knife',
        'Rifle',
        'Cases',
        'Imported knife',
        'Imported',
      ],
      CounterStrikeSort.gain: [
        'Rifle',
        'Cases',
        'Knife',
        'Imported knife',
        'Imported',
      ],
      CounterStrikeSort.priceTrend: [
        'Cases',
        'Imported knife',
        'Rifle',
        'Knife',
        'Imported',
      ],
      CounterStrikeSort.demand: [
        'Imported knife',
        'Cases',
        'Rifle',
        'Knife',
        'Imported',
      ],
      CounterStrikeSort.boughtAt: [
        'Knife',
        'Cases',
        'Rifle',
        'Imported knife',
        'Imported',
      ],
      CounterStrikeSort.incomplete: ['Imported knife', 'Imported'],
    });
  });

  test('should_compareSalesWithSupply_when_ratingDemand', () {
    final entries = [
      _entry('Hardly for sale', value: 1, monthSales: 0, listings: 9),
      _entry('Sells fast', value: 1, monthSales: 42, listings: 20),
      _entry('Sells slowly', value: 1, monthSales: 30, listings: 60),
      _entry('Too many copies', value: 1, monthSales: 5859, listings: 49586),
      _entry('Never sells', value: 1, monthSales: 0, listings: 50),
      _entry('Unknown', value: 1, monthSales: 42),
    ];

    final demands = [for (final entry in entries) entry.demand];

    expect(demands, [
      CounterStrikeDemand.rare,
      CounterStrikeDemand.high,
      CounterStrikeDemand.medium,
      CounterStrikeDemand.low,
      CounterStrikeDemand.low,
      null,
    ]);
  });
}

CounterStrikeEntry _entry(
  String name, {
  required double value,
  double? purchase,
  int? year,
  int quantity = 1,
  int? weekSales,
  int? monthSales,
  int? listings,
}) => CounterStrikeEntry(
  id: 0,
  marketHashName: name,
  imageId: '',
  currentValue: value,
  purchaseValue: purchase,
  boughtAt: year == null ? null : DateTime(year),
  quantity: quantity,
  weekSales: weekSales,
  monthSales: monthSales,
  listings: listings,
  monthPrice: value / (weekSales ?? 1),
);

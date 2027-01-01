import 'package:flutter_test/flutter_test.dart';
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
      ),
      _entry('Imported', value: 50),
      _entry('Knife', value: 160, purchase: 180, year: 2025),
      _entry('Rifle', value: 200, purchase: 150, year: 2023),
      _entry('Imported knife', value: 300, weekSales: 9),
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
        'Cases',
        'Rifle',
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
        'Cases',
        'Imported knife',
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
}

CounterStrikeEntry _entry(
  String name, {
  required double value,
  double? purchase,
  int? year,
  int quantity = 1,
  int? weekSales,
}) => CounterStrikeEntry(
  id: 0,
  marketHashName: name,
  imageId: '',
  currentValue: value,
  purchaseValue: purchase,
  boughtAt: year == null ? null : DateTime(year),
  quantity: quantity,
  weekSales: weekSales,
  monthPrice: value / (weekSales ?? 1),
);

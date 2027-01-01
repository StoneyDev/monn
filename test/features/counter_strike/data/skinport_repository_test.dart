import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/skinport_api.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';

import '../../../utils.dart';

void main() {
  test('should_priceOnlyQuotedItems_when_entriesAreStale', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now();
    CounterStrikeEntriesCompanion entry(String name, {DateTime? lastUpdate}) =>
        CounterStrikeEntriesCompanion.insert(
          boughtAt: Value(now),
          lastUpdate: Value(lastUpdate),
          marketHashName: name,
          imageId: '',
          purchaseValue: const Value(10),
          currentValue: 10,
          quantity: 1,
        );
    await db.batch(
      (batch) => batch.insertAll(db.counterStrikeEntries, [
        entry('Fresh', lastUpdate: now),
        entry('Sold this week'),
        entry('Sold last month'),
        entry('Doppler'),
      ]),
    );
    final api = _FakeSkinportApi([
      _sales('Sold this week', week: 20, month: 30),
      _sales('Sold last month', month: 30),
      _sales('Doppler', week: 500, version: 'Ruby'),
    ]);
    final container = createContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        skinportRepositoryProvider.overrideWithValue(SkinportRepository(api)),
      ],
    )..listen(refreshCounterStrikePricesProvider, (_, _) {});

    await container.read(refreshCounterStrikePricesProvider.future);

    final entries = await db.select(db.counterStrikeEntries).get();
    expect(api.requested, 'Sold this week,Sold last month,Doppler');
    expect(entries.map((entry) => entry.currentValue), [10, 20, 30, 10]);
    expect(entries.last.lastUpdate, isNull);
  });
}

SkinportSales _sales(
  String name, {
  double? week,
  double? month,
  String? version,
}) => SkinportSales(
  marketHashName: name,
  version: version,
  last7Days: SkinportPeriod(median: week),
  last30Days: SkinportPeriod(median: month),
  last90Days: const SkinportPeriod(),
);

class _FakeSkinportApi implements SkinportApi {
  _FakeSkinportApi(this.sales);

  final List<SkinportSales> sales;
  String? requested;

  @override
  Future<List<SkinportSales>> getSalesHistory(String marketHashNames) async {
    requested = marketHashNames;
    return sales;
  }
}

import 'package:drift/drift.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/shared/domain/payout_report_data.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_strike_repository.g.dart';

class CounterStrikeRepository {
  const CounterStrikeRepository(this._db);

  final AppDatabase _db;

  Stream<List<CounterStrikeEntry>> watchCounterStrikes() {
    final query = _db.select(_db.counterStrikeEntries)
      ..orderBy([
        (t) => OrderingTerm.desc(t.purchaseValue),
        (t) => OrderingTerm.desc(t.currentValue),
      ]);
    return query.watch();
  }

  Future<List<CounterStrikeEntry>> getCounterStrikes() {
    return _db.select(_db.counterStrikeEntries).get();
  }

  Future<void> editCounterStrike(
    CounterStrikeEntriesCompanion newCounterStrike,
  ) {
    return _db
        .into(_db.counterStrikeEntries)
        .insertOnConflictUpdate(newCounterStrike);
  }

  Future<void> applySync(SteamSync sync) {
    final entries = _db.counterStrikeEntries;
    return _db.batch((batch) {
      batch
        ..deleteWhere(
          entries,
          (row) => row.id.isNotIn(sync.updated.map((entry) => entry.id)),
        )
        ..replaceAll(entries, sync.updated)
        ..insertAll(entries, [
          for (final item in sync.added)
            CounterStrikeEntriesCompanion.insert(
              marketHashName: item.marketHashName,
              imageId: item.imageId,
              quantity: item.quantity,
              wear: Value(item.wear),
              currentValue: item.price ?? 0,
              lastUpdate: Value(item.price == null ? null : .now()),
            ),
        ]);
    });
  }

  Future<void> updateListings(Map<String, int> listings) {
    return _db.batch((batch) {
      for (final MapEntry(key: marketHashName, value: count)
          in listings.entries) {
        batch.update(
          _db.counterStrikeEntries,
          CounterStrikeEntriesCompanion(
            listings: Value(count),
            listingsUpdate: Value(.now()),
          ),
          where: (row) => row.marketHashName.equals(marketHashName),
        );
      }
    });
  }

  Future<void> updateSales(Map<String, SkinportSales> sales) {
    return _db.batch((batch) {
      for (final MapEntry(key: marketHashName, value: sale) in sales.entries) {
        batch.update(
          _db.counterStrikeEntries,
          CounterStrikeEntriesCompanion(
            currentValue: .absentIfNull(sale.price),
            weekSales: Value(sale.last7Days.volume),
            monthSales: Value(sale.last30Days.volume),
            monthPrice: Value(sale.last30Days.median),
            lastUpdate: Value(.now()),
          ),
          where: (row) => row.marketHashName.equals(marketHashName),
        );
      }
    });
  }
}

@Riverpod(keepAlive: true)
CounterStrikeRepository counterStrikeRepository(Ref ref) {
  return CounterStrikeRepository(ref.watch(appDatabaseProvider));
}

@riverpod
Stream<List<CounterStrikeEntry>> watchCounterStrikes(Ref ref) {
  final repository = ref.watch(counterStrikeRepositoryProvider);
  return repository.watchCounterStrikes();
}

@riverpod
Stream<PayoutReportData> watchPayoutReportCounterStrike(Ref ref) async* {
  final repository = ref.watch(counterStrikeRepositoryProvider);

  await for (final results in repository.watchCounterStrikes()) {
    final (totalValue, totalPurchase) = results.fold<(double, double)>(
      (0, 0),
      (totals, e) => (
        totals.$1 + (e.currentValue * e.quantity),
        totals.$2 + ((e.purchaseValue ?? e.currentValue) * e.quantity),
      ),
    );

    yield PayoutReportData(
      finalAmount: double.parse(totalValue.toStringAsFixed(2)),
      totalNetProfit: double.parse(
        (totalValue - totalPurchase).toStringAsFixed(2),
      ),
    );
  }
}

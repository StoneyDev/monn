import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/skinport_api.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';

import '../../../utils.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('monn_skinport_');
    addTearDown(() => directory.delete(recursive: true));
  });

  test('should_priceOnlyQuotedItems_when_entriesAreStale', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now();
    CounterStrikeEntriesCompanion entry(
      String name, {
      DateTime? lastUpdate,
      int? weekSales,
    }) => CounterStrikeEntriesCompanion.insert(
      boughtAt: Value(now),
      lastUpdate: Value(lastUpdate),
      marketHashName: name,
      imageId: '',
      purchaseValue: const Value(10),
      currentValue: 10,
      quantity: 1,
      weekSales: Value(weekSales),
    );
    await db.batch(
      (batch) => batch.insertAll(db.counterStrikeEntries, [
        entry('Fresh', lastUpdate: now, weekSales: 0),
        entry('Sold this week'),
        entry('Sold last month'),
        entry('Doppler'),
      ]),
    );
    final api = _FakeSkinportApi([
      _sales('Sold this week', week: 36, month: 30, volumes: (14, 30)),
      _sales('Sold last month', month: 30),
      _sales('Doppler', week: 500, version: 'Ruby'),
    ]);
    final container = createContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        skinportRepositoryProvider.overrideWithValue(
          SkinportRepository(api, () async => directory),
        ),
      ],
    )..listen(refreshCounterStrikePricesProvider, (_, _) {});

    await container.read(refreshCounterStrikePricesProvider.future);

    final entries = await db.select(db.counterStrikeEntries).get();
    expect(api.requested, 'Sold this week,Sold last month,Doppler');
    expect(entries.map((entry) => entry.currentValue), [10, 36, 30, 10]);
    expect(entries.map((entry) => entry.weekSales), [0, 14, 0, null]);
    expect(entries.map((entry) => entry.listings), [0, 12, 0, 7]);
    expect(entries.map((entry) => entry.priceTrend?.round()), [
      null,
      20,
      null,
      null,
    ]);
    expect(entries.map((entry) => entry.demandTrend?.round()), [
      null,
      100,
      null,
      null,
    ]);
    expect(entries.last.lastUpdate, isNull);
  });

  test('should_downloadMarketOnce_when_askedTwiceTheSameDay', () async {
    final api = _FakeSkinportApi([]);
    final repository = SkinportRepository(api, () async => directory);
    await repository.getListings({'Doppler'});

    final listings = await repository.getListings({'Sold this week'});

    expect(api.downloads, 1);
    expect(listings, {'Sold this week': 12});
  });
}

SkinportSales _sales(
  String name, {
  double? week,
  double? month,
  String? version,
  (int, int) volumes = (0, 0),
}) => SkinportSales(
  marketHashName: name,
  version: version,
  last7Days: SkinportPeriod(median: week, volume: volumes.$1),
  last30Days: SkinportPeriod(median: month, volume: volumes.$2),
  last90Days: const SkinportPeriod(),
);

class _FakeSkinportApi implements SkinportApi {
  _FakeSkinportApi(this.sales);

  final List<SkinportSales> sales;
  String? requested;
  int downloads = 0;

  /// 12 "Sold this week", and a "Doppler" in two phases of 3 and 4 copies.
  @override
  Future<List<int>> getItems() async {
    downloads++;
    return base64Decode(
      'G98AyI3UYM2YY0G0zdQvf1EtfqoioigYxMnGwhgmkVSVTg5AUnqA2dcCiShpi7AFHOTFyoqW'
      'dxLCRw2PP1Myj/IMaqKcFVgYdAwE2jNq7BH/uPae/UYo2lF665fsctLPp5qQeHuxzt4Mw0k=',
    );
  }

  @override
  Future<List<SkinportSales>> getSalesHistory(String marketHashNames) async {
    requested = marketHashNames;
    return sales;
  }
}

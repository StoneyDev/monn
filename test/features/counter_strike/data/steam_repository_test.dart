import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/steam_api.dart';
import 'package:monn/features/counter_strike/data/steam_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/shared/local/database.dart';

void main() {
  test('should_groupCopiesAndReadFloat_when_inventoryIsPublic', () async {
    const repository = SteamRepository(_FakeSteamApi());

    final items = await repository.getInventory('someone');

    expect(
      items.map((item) => (item.marketHashName, item.quantity, item.wear)),
      [
        ('Prisma Case', 2, null),
        ('AK-47 | Redline (Field-Tested)', 1, .379999),
      ],
    );
  });

  test('should_refuseInventory_when_itemsAreLeftOut', () async {
    const repository = SteamRepository(_FakeSteamApi(isTruncated: true));

    final inventory = repository.getInventory('someone');

    await expectLater(inventory, throwsA(isA<SteamInventoryTooLarge>()));
  });

  test('should_replaceItemsButKeepPurchases_when_importing', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = CounterStrikeRepository(db);
    await db.batch(
      (batch) => batch.insertAll(db.counterStrikeEntries, [
        _entry('Prisma Case', quantity: 3),
        _entry('★ Ursus Knife | Fade'),
        _entry('Sold Case'),
        _entry('Horizon Case', quantity: 4),
        _entry('★ Flip Knife | Doppler (Factory New)'),
      ]),
    );
    final inventory = [
      _item('Prisma Case', quantity: 5, price: 1),
      _item('★ Ursus Knife | Fade (Factory New)', price: 160, wear: .02),
      _item('AK-47 | Redline (Field-Tested)', price: 30),
      _item('Cheap Case', quantity: 9, price: 1),
      _item('Horizon Case', price: 1),
      _item('★ Flip Knife | Doppler (Factory New)', quantity: 2),
    ];

    final sync = inventory.syncWith(
      await repository.getCounterStrikes(),
      minimumValue: 10,
    );
    await repository.applySync(sync);

    final entries = await repository.getCounterStrikes();
    expect(sync.removed.map((e) => (e.marketHashName, e.quantity)), [
      ('Horizon Case', 3),
      ('Sold Case', 1),
    ]);
    expect(
      entries.map(
        (e) => (e.marketHashName, e.quantity, e.purchaseValue, e.wear),
      ),
      [
        ('Prisma Case', 3, 7, null),
        ('★ Ursus Knife | Fade (Factory New)', 1, 7, .02),
        ('Horizon Case', 1, 7, null),
        ('★ Flip Knife | Doppler (Factory New)', 1, 7, null),
        ('Prisma Case', 2, null, null),
        ('AK-47 | Redline (Field-Tested)', 1, null, null),
        ('★ Flip Knife | Doppler (Factory New)', 1, null, null),
      ],
    );
    expect(entries.map((e) => e.currentValue), everyElement(isPositive));
  });

  test('should_beLarge_when_changesReachHundredEuros', () {
    final small = [_item('Case', price: 99)];
    final large = [_item('Case', price: 50, quantity: 2)];

    final areLarge = [
      for (final items in [small, large])
        items.syncWith([], minimumValue: 10).isLarge,
    ];

    expect(areLarge, [false, true]);
  });
}

SteamItem _item(String name, {double? price, int quantity = 1, double? wear}) =>
    SteamItem(
      marketHashName: name,
      imageId: '',
      quantity: quantity,
      wear: wear,
      price: price,
    );

CounterStrikeEntriesCompanion _entry(String name, {int quantity = 1}) =>
    CounterStrikeEntriesCompanion.insert(
      boughtAt: Value(DateTime(2026)),
      marketHashName: name,
      imageId: '',
      purchaseValue: const Value(7),
      currentValue: 1,
      quantity: quantity,
    );

class _FakeSteamApi implements SteamApi {
  const _FakeSteamApi({this.isTruncated = false});

  final bool isTruncated;

  static const _steamId = '76561190000000000';

  @override
  Future<String> getProfile(String username) async =>
      '<profile><steamID64>$_steamId</steamID64></profile>';

  @override
  Future<String> getInventory(String steamId) async {
    expect(steamId, _steamId);
    return jsonEncode({
      if (isTruncated) 'more_items': 1,
      'assets': [
        for (final (assetId, classId) in [
          ('1', 'case'),
          ('2', 'ak'),
          ('3', 'case'),
        ])
          {
            'assetid': assetId,
            'classid': classId,
            'instanceid': '0',
            'amount': '1',
          },
      ],
      'descriptions': [
        for (final (classId, name) in [
          ('case', 'Prisma Case'),
          ('ak', 'AK-47 | Redline (Field-Tested)'),
        ])
          {
            'classid': classId,
            'instanceid': '0',
            'icon_url': 'icon',
            'market_hash_name': name,
          },
      ],
      'asset_properties': [
        {
          'assetid': '2',
          'asset_properties': [
            {'propertyid': 1, 'int_value': '774'},
            {'propertyid': 2, 'float_value': '0.3799999952316284'},
          ],
        },
      ],
    });
  }
}

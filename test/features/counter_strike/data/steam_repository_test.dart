import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/steam_api.dart';
import 'package:monn/features/counter_strike/data/steam_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/shared/local/database.dart';

void main() {
  test('should_groupCopiesAndReadFloat_when_inventoryIsPublic', () async {
    const repository = SteamRepository(_FakeSteamApi());

    final items = await repository.getInventory(
      'https://steamcommunity.com/id/someone/',
    );

    expect(
      items.map((item) => (item.marketHashName, item.quantity, item.wear)),
      [
        ('Prisma Case', 2, null),
        ('AK-47 | Redline (Field-Tested)', 1, .379999),
      ],
    );
  });

  test('should_keepOnlyMissingCopies_when_itemsAreTracked', () {
    final entries = [
      _entry('Prisma Case', quantity: 3),
      _entry('AK-47 | Redline'),
      _entry('★ Ursus Knife | Fade (Factory New)'),
    ];

    final items = [
      _item('Prisma Case', quantity: 5),
      _item('AK-47 | Redline (Field-Tested)'),
      _item('★ Ursus Knife | Fade (Factory New)'),
      _item('★ Ursus Knife | Fade (Minimal Wear)'),
    ].withoutTracked(entries);

    expect(items.map((item) => (item.marketHashName, item.quantity)), [
      ('Prisma Case', 2),
      ('★ Ursus Knife | Fade (Minimal Wear)', 1),
    ]);
  });
}

SteamItem _item(String name, {int quantity = 1}) =>
    SteamItem(marketHashName: name, imageId: '', quantity: quantity);

CounterStrikeEntry _entry(String name, {int quantity = 1}) =>
    CounterStrikeEntry(
      id: 0,
      boughtAt: DateTime(2026),
      marketHashName: name,
      imageId: '',
      purchaseValue: 1,
      currentValue: 1,
      quantity: quantity,
    );

class _FakeSteamApi implements SteamApi {
  const _FakeSteamApi();

  static const _steamId = '76561190000000000';

  @override
  Future<String> getProfile(String name) async =>
      '<profile><steamID64>$_steamId</steamID64></profile>';

  @override
  Future<String> getInventory(String steamId) async {
    expect(steamId, _steamId);
    return jsonEncode({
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

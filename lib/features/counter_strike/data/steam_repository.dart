import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:monn/features/counter_strike/data/steam_api.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'steam_repository.g.dart';

typedef _Json = Map<String, dynamic>;

class SteamInventoryTooLarge implements Exception {}

class SteamRepository {
  const SteamRepository(this._api);

  static const _wearPropertyId = 2;

  final SteamApi _api;

  /// The CS2 inventory of a Steam [username], which has to be public.
  Future<List<SteamItem>> getInventory(String username) async {
    final response = await _api.getInventory(await _steamId(username));
    final inventory = jsonDecode(response) as _Json;
    // The items left out would look sold.
    if (inventory.containsKey('more_items')) throw SteamInventoryTooLarge();
    final descriptions = {
      for (final description in _list(inventory, 'descriptions'))
        _descriptionKey(description): description,
    };
    final wears = {
      for (final asset in _list(inventory, 'asset_properties'))
        for (final property in _list(asset, 'asset_properties'))
          if (property['propertyid'] == _wearPropertyId)
            asset['assetid']: _wear(property['float_value'] as String),
    };
    final copies = _list(inventory, 'assets').groupListsBy(
      (asset) =>
          descriptions[_descriptionKey(asset)]!['market_hash_name'] as String,
    );

    return [
      for (final MapEntry(key: marketHashName, value: assets) in copies.entries)
        SteamItem(
          marketHashName: marketHashName,
          imageId:
              descriptions[_descriptionKey(assets.first)]!['icon_url']
                  as String,
          quantity: assets.map((asset) => int.parse('${asset['amount']}')).sum,
          wear: assets.length == 1 ? wears[assets.single['assetid']] : null,
        ),
    ];
  }

  Future<String> _steamId(String username) async {
    final xml = await _api.getProfile(username);
    return RegExp(r'<steamID64>(\d+)').firstMatch(xml)?[1] ??
        (throw const FormatException('Unknown Steam profile'));
  }

  List<_Json> _list(_Json json, String key) =>
      (json[key] as List? ?? []).cast<_Json>();

  (Object?, Object?) _descriptionKey(_Json json) =>
      (json['classid'], json['instanceid']);

  /// Cut, as rounding could move the item to the next exterior.
  double _wear(String float) => (double.parse(float) * 1e6).floor() / 1e6;
}

@Riverpod(keepAlive: true)
SteamRepository steamRepository(Ref ref) {
  const timeout = Duration(seconds: 15);
  return SteamRepository(
    SteamApi(
      Dio(BaseOptions(connectTimeout: timeout, receiveTimeout: timeout)),
    ),
  );
}

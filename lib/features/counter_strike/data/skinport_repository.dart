import 'dart:convert';
import 'dart:io';

import 'package:brotli/brotli.dart';
import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_api.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:monn/shared/extensions/file_cache.dart';
import 'package:monn/utils/never_retry.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'skinport_repository.g.dart';

class SkinportRepository {
  const SkinportRepository(this._api, this._directory);

  /// Skinport refuses longer requests.
  static const _maxNames = 100;

  static const _listingsDuration = Duration(days: 1);

  final SkinportApi _api;
  final Future<Directory> Function() _directory;

  /// Sales in euros by `market_hash_name`. Items that were not sold recently
  /// are absent, as are Dopplers, whose phase is unknown.
  Future<Map<String, SkinportSales>> getSales(
    Set<String> marketHashNames,
  ) async {
    final sales = await Future.wait([
      for (final names in marketHashNames.slices(_maxNames))
        _api.getSalesHistory(names.join(',')),
    ]);

    return {
      for (final sale in sales.flattened)
        if (sale.price != null && sale.version == null)
          sale.marketHashName: sale,
    };
  }

  Future<bool> hasFreshListings() async =>
      (await _listingsFile()).isYoungerThan(_listingsDuration);

  /// Number of copies for sale by `market_hash_name`. The whole market comes at
  /// once, so it is kept for the items added during the day.
  Future<Map<String, int>> getListings(Set<String> marketHashNames) async {
    final cache = await _listingsFile();
    if (cache.isYoungerThan(_listingsDuration)) {
      try {
        final items = await cache.readAsBytes();
        return await compute(_countListings, (items, marketHashNames));
      } on Object {
        // Unreadable, so downloaded again.
      }
    }

    final items = await _api.getItems();
    final listings = await compute(_countListings, (items, marketHashNames));
    await cache.replaceWith(items);
    return listings;
  }

  Future<File> _listingsFile() async =>
      File(p.join((await _directory()).path, 'skinport_items.json.br'));
}

Map<String, int> _countListings((List<int>, Set<String>) message) {
  final (bytes, marketHashNames) = message;
  final listings = {for (final name in marketHashNames) name: 0};

  for (final item in jsonDecode(brotli.decodeToString(bytes)) as List) {
    if (item case {
      'market_hash_name': final String name,
      'quantity': final int quantity,
    } when listings.containsKey(name)) {
      // Dopplers come once per phase.
      listings.update(name, (count) => count + quantity);
    }
  }
  return listings;
}

@Riverpod(keepAlive: true)
SkinportRepository skinportRepository(Ref ref) {
  const timeout = Duration(seconds: 15);
  return SkinportRepository(
    SkinportApi(
      Dio(
        BaseOptions(
          connectTimeout: timeout,
          receiveTimeout: timeout,
          // Skinport only answers in Brotli, which Dart does not decode.
          headers: {'Accept-Encoding': 'br'},
          responseDecoder: (bytes, _, _) => brotli.decodeToString(bytes),
        ),
      ),
    ),
    getApplicationCacheDirectory,
  );
}

@Riverpod(retry: neverRetry)
Future<void> refreshCounterStrikePrices(Ref ref) async {
  final repository = ref.watch(counterStrikeRepositoryProvider);
  final skinportRepository = ref.watch(skinportRepositoryProvider);
  final now = DateTime.now();

  final entries = await repository.getCounterStrikes();
  if (entries.isEmpty) return;

  final staleNames = {
    for (final entry in entries)
      if (entry.lastUpdate == null ||
          entry.weekSales == null ||
          now.isAfter(entry.lastUpdate!.add(const Duration(minutes: 30))))
        entry.marketHashName,
  };
  if (staleNames.isNotEmpty) {
    await repository.updateSales(await skinportRepository.getSales(staleNames));
  }

  if (entries.every((entry) => entry.listings != null) &&
      await skinportRepository.hasFreshListings()) {
    return;
  }

  await repository.updateListings(
    await skinportRepository.getListings({
      for (final entry in entries) entry.marketHashName,
    }),
  );
}

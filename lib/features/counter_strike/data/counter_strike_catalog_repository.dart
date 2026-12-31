import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:monn/features/counter_strike/data/counter_strike_catalog_api.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_strike_catalog_repository.g.dart';

typedef _Json = Map<String, dynamic>;

class CounterStrikeCatalogRepository {
  const CounterStrikeCatalogRepository(this._api, this._directory);

  static const _cacheDuration = Duration(days: 30);

  final CounterStrikeCatalogApi _api;
  final Future<Directory> Function() _directory;

  Future<List<CounterStrikeItem>> getCatalog() async {
    final cache = await _cacheFile();
    if (!cache.existsSync()) return await refresh();

    final expiresAt = cache.lastModifiedSync().add(_cacheDuration);
    if (DateTime.now().isAfter(expiresAt)) {
      try {
        return await refresh();
      } on DioException {
        // Offline, an old catalog only lacks the latest releases.
      }
    }

    return await compute(_decodeCatalog, await cache.readAsString());
  }

  Future<List<CounterStrikeItem>> refresh() async {
    final [skins, crates] = await Future.wait([
      _api.getSkins(),
      _api.getCrates(),
    ]);
    final catalog = await compute(_buildCatalog, (skins, crates));

    // Renamed once complete, so an interrupted write cannot corrupt the cache.
    final cache = await _cacheFile();
    final download = File('${cache.path}.download');
    await download.writeAsString(catalog, flush: true);
    await download.rename(cache.path);

    return await compute(_decodeCatalog, catalog);
  }

  Future<File> _cacheFile() async =>
      File(p.join((await _directory()).path, 'counter_strike_catalog.json'));
}

List<CounterStrikeItem> _decodeCatalog(String catalog) => [
  for (final item in jsonDecode(catalog) as List)
    CounterStrikeItem.fromJson(item as _Json),
];

/// Keeps the few fields the app needs out of the 13 MB of source files.
String _buildCatalog((String, String) sources) {
  final (skins, crates) = sources;
  final items = <String, CounterStrikeItem>{};

  for (final skin in (jsonDecode(skins) as List).cast<_Json>()) {
    final category = (skin['category'] as _Json)['name'] as String;
    final wears = [
      for (final wear in skin['wears'] as List? ?? [])
        (wear as _Json)['name'] as String,
    ];
    final item = CounterStrikeItem(
      name: skin['name'] as String,
      imageId: _imageId(skin),
      category:
          CounterStrikeCategory.values.asNameMap()[category.toLowerCase()] ??
          .equipment,
      exteriors: [
        for (final exterior in CounterStrikeExterior.values)
          if (wears.contains(exterior.label)) exterior,
      ],
      hasStatTrak: skin['stattrak'] as bool,
    );
    // Finishes sharing a name (Doppler phases) are one item on the market.
    items.putIfAbsent(item.name, () => item);
  }

  for (final crate in (jsonDecode(crates) as List).cast<_Json>()) {
    final name = crate['market_hash_name'] as String?;
    if (name == null || crate['type'] == 'Graffiti') continue;

    items[name] = CounterStrikeItem(
      name: name,
      imageId: _imageId(crate),
      category: crate['type'] == 'Case' ? .cases : .capsules,
    );
  }

  return jsonEncode(
    items.values
        .sortedBy((item) => item.name)
        .sortedBy<num>((item) => item.category.index),
  );
}

String _imageId(_Json item) => (item['image'] as String).split('/').last;

@Riverpod(keepAlive: true)
CounterStrikeCatalogRepository counterStrikeCatalogRepository(Ref ref) {
  return CounterStrikeCatalogRepository(
    CounterStrikeCatalogApi(
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ),
    ),
    getApplicationSupportDirectory,
  );
}

@Riverpod(keepAlive: true)
Future<List<CounterStrikeItem>> getCounterStrikeCatalog(Ref ref) {
  return ref.watch(counterStrikeCatalogRepositoryProvider).getCatalog();
}

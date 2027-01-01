import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/counter_strike/data/counter_strike_catalog_api.dart';
import 'package:monn/features/counter_strike/data/counter_strike_catalog_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';

void main() {
  late Directory directory;
  late _FakeCatalogApi api;
  late CounterStrikeCatalogRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('monn_catalog_');
    addTearDown(() => directory.delete(recursive: true));
    api = _FakeCatalogApi();
    repository = CounterStrikeCatalogRepository(api, () async => directory);
  });

  test('should_downloadOnlyOnce_when_cacheIsFresh', () async {
    await repository.getCatalog();

    final catalog = await repository.getCatalog();

    expect(api.downloads, 1);
    expect(catalog.map((item) => item.name), [
      '★ Bayonet | Doppler',
      'AK-47 | Bloodsport',
      'Prisma Case',
    ]);
    expect(catalog[1].imageId, 'AK-47 | Bloodsport');
    expect(catalog[1].exteriors, [
      CounterStrikeExterior.factoryNew,
      CounterStrikeExterior.fieldTested,
    ]);
    expect(catalog[1].matches('ak47 blood'), isTrue);
  });

  test('should_keepOldCatalog_when_offlineAndExpired', () async {
    await repository.getCatalog();
    await (directory.listSync().single as File).setLastModified(DateTime(2020));
    api.isOffline = true;

    final catalog = await repository.getCatalog();

    expect(catalog, hasLength(3));
  });

  test('should_downloadAgain_when_cacheIsUnreadable', () async {
    await repository.getCatalog();
    (directory.listSync().single as File).writeAsStringSync('[{"name": 1}]');

    final catalog = await repository.getCatalog();

    expect(api.downloads, 2);
    expect(catalog, hasLength(3));
  });
}

class _FakeCatalogApi implements CounterStrikeCatalogApi {
  int downloads = 0;
  bool isOffline = false;

  @override
  Future<String> getSkins() async {
    if (isOffline) throw DioException(requestOptions: RequestOptions());
    downloads++;
    return jsonEncode([
      _skin('AK-47 | Bloodsport', 'Rifles', ['Field-Tested', 'Factory New']),
      for (final _ in ['Phase 1', 'Phase 2'])
        _skin('★ Bayonet | Doppler', 'Knives', ['Factory New']),
    ]);
  }

  @override
  Future<String> getCrates() async => jsonEncode([
    {'market_hash_name': 'Prisma Case', 'type': 'Case', 'image': ''},
    {'market_hash_name': 'Graffiti Box', 'type': 'Graffiti', 'image': ''},
    {'market_hash_name': null, 'type': null, 'image': ''},
  ]);

  Map<String, dynamic> _skin(
    String name,
    String category,
    List<String> wears,
  ) => {
    'name': name,
    'image': 'https://steam.test/economy/image/$name',
    'category': {'name': category},
    'wears': [
      for (final wear in wears) {'name': wear},
    ],
    'stattrak': true,
  };
}

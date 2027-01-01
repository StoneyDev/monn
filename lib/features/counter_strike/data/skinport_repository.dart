import 'package:brotli/brotli.dart';
import 'package:dio/dio.dart';
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_api.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'skinport_repository.g.dart';

class SkinportRepository {
  const SkinportRepository(this._api);

  final SkinportApi _api;

  /// Sales in euros by `market_hash_name`. Items that were not sold recently
  /// are absent, as are Dopplers, whose phase is unknown.
  Future<Map<String, SkinportSales>> getSales(
    Set<String> marketHashNames,
  ) async {
    final sales = await _api.getSalesHistory(marketHashNames.join(','));

    return {
      for (final sale in sales)
        if (sale.price != null && sale.version == null)
          sale.marketHashName: sale,
    };
  }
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
  );
}

@riverpod
Future<void> refreshCounterStrikePrices(Ref ref) async {
  final repository = ref.watch(counterStrikeRepositoryProvider);
  final skinportRepository = ref.watch(skinportRepositoryProvider);
  final now = DateTime.now();

  final staleNames = {
    for (final entry in await repository.getCounterStrikes())
      if (entry.lastUpdate == null ||
          entry.weekSales == null ||
          now.isAfter(entry.lastUpdate!.add(const Duration(minutes: 30))))
        entry.marketHashName,
  };
  if (staleNames.isEmpty) return;

  await repository.updateSales(await skinportRepository.getSales(staleNames));
}

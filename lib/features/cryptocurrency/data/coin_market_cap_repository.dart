import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:monn/features/cryptocurrency/data/coin_market_cap_api.dart';
import 'package:monn/features/cryptocurrency/data/cryptocurrency_repository.dart';
import 'package:monn/features/cryptocurrency/domain/cryptocurrency.dart';
import 'package:monn/shared/extensions/string_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'coin_market_cap_repository.g.dart';

class CoinMarketCapRepository {
  const CoinMarketCapRepository(this._api);

  final CoinMarketCapApi _api;

  // One currency per request: the free plan rejects multiple conversions.
  Future<Map<String, double>> getCryptoPriceMarket(
    String slug, {
    required String currency,
  }) async {
    final response = await _api.getCryptoPriceMarket(slug, currency);
    return {
      for (final crypto in response.data.values)
        crypto.slug: crypto.quote[currency]!.price,
    };
  }
}

@Riverpod(keepAlive: true)
CoinMarketCapRepository coinMarketCapRepository(Ref ref) {
  const timeout = Duration(seconds: 15);
  final dio = Dio(
    BaseOptions(
      connectTimeout: timeout,
      receiveTimeout: timeout,
      headers: {
        'X-CMC_PRO_API_KEY': const String.fromEnvironment(
          'COIN_MARKET_CAP_KEY',
        ),
      },
    ),
  );
  return CoinMarketCapRepository(CoinMarketCapApi(dio));
}

@riverpod
Future<List<CryptocurrencyEntry>> getCryptoPriceMarket(Ref ref) async {
  final repository = ref.watch(coinMarketCapRepositoryProvider);
  final cryptoRepository = ref.watch(cryptocurrencyRepositoryProvider);
  final now = DateTime.now();
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: <String>{'lastCryptoUpdate'},
    ),
  );

  final lastCryptoUpdate = prefs.getString('lastCryptoUpdate');
  final isFresh =
      lastCryptoUpdate != null &&
      now.difference(DateTime.parse(lastCryptoUpdate)).inMinutes < 30;

  final cryptocurrencies = [
    for (final type in CryptoType.values)
      await cryptoRepository.getOrCreateCryptocurrency(type),
  ];

  // Entries saved before the euro price existed need it without waiting.
  if (isFresh && cryptocurrencies.every((e) => e.priceMarketEur != null)) {
    return cryptocurrencies;
  }

  final slugs = CryptoType.values.map((e) => e.name.toKebabCase()).join(',');
  final usdPrices = await repository.getCryptoPriceMarket(
    slugs,
    currency: 'USD',
  );
  final eurPrices = await repository.getCryptoPriceMarket(
    slugs,
    currency: 'EUR',
  );
  await prefs.setString('lastCryptoUpdate', now.toIso8601String());

  final updatedCryptocurrencies = <CryptocurrencyEntry>[];

  for (final crypto in cryptocurrencies) {
    final slug = crypto.cryptoType.name.toKebabCase();
    final companion = CryptocurrencyEntriesCompanion(
      type: Value(crypto.type),
      priceMarket: Value(usdPrices[slug]!),
      priceMarketEur: Value(eurPrices[slug]),
      lastUpdate: Value(now),
    );
    await cryptoRepository.editCryptocurrency(companion);
    updatedCryptocurrencies.add(crypto.copyWithCompanion(companion));
  }

  return updatedCryptocurrencies;
}

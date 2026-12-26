import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/cryptocurrency/data/coin_market_cap_api.dart';
import 'package:monn/features/cryptocurrency/data/coin_market_cap_repository.dart';
import 'package:monn/features/cryptocurrency/domain/coin_market_cap.dart';
import 'package:monn/features/cryptocurrency/domain/cryptocurrency.dart';
import 'package:monn/shared/extensions/string_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../utils.dart';

void main() {
  test('should fetch both prices when the euro price is missing', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await SharedPreferencesAsync().setString(
      'lastCryptoUpdate',
      DateTime.now().toIso8601String(),
    );
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.cryptocurrencyEntries)
        .insert(
          CryptocurrencyEntriesCompanion.insert(
            type: CryptoType.bitcoin.name,
            priceMarket: const Value(90),
          ),
        );
    final container = createContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        coinMarketCapRepositoryProvider.overrideWithValue(
          CoinMarketCapRepository(_FakeCoinMarketCapApi()),
        ),
      ],
    );

    // Act
    await container.read(getCryptoPriceMarketProvider.future);

    // Assert
    final cryptos = await db.select(db.cryptocurrencyEntries).get();
    expect(
      cryptos.map((crypto) => (crypto.priceMarket, crypto.priceMarketEur)),
      everyElement((100, 85)),
    );
  });
}

class _FakeCoinMarketCapApi implements CoinMarketCapApi {
  @override
  Future<CoinMarketCapResponse> getCryptoPriceMarket(
    String slug,
    String currency,
  ) async => CoinMarketCapResponse.fromJson({
    'data': {
      for (final type in CryptoType.values)
        '${type.index}': {
          'id': type.index,
          'name': type.name,
          'symbol': type.name,
          'slug': type.name.toKebabCase(),
          'quote': {
            currency: {
              'price': currency == 'EUR' ? 85 : 100,
              'last_updated': '2026-12-26T00:00:00.000Z',
            },
          },
        },
    },
  });
}

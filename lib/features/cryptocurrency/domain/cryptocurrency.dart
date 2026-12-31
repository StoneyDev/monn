import 'package:monn/shared/local/database.dart';

// EUR/USD rate of December 2026, to update when it moves significantly.
// Prices are in dollars, investments in euros.
const usdPerEur = 1.07;

enum CryptoType {
  bitcoin('Bitcoin', 'BTC'),
  ethereum('Ethereum', 'ETH'),
  chainlink('Chainlink', 'LINK'),
  tether('Tether', 'USDT'),
  usdCoin('USD Coin', 'USDC');

  const CryptoType(this.label, this.symbol);

  final String label;
  final String symbol;
}

extension CryptocurrencyEntryX on CryptocurrencyEntry {
  CryptoType get cryptoType => CryptoType.values.byName(type);
}

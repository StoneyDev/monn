import 'package:collection/collection.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/shared/local/database.dart';

/// All the copies of an item in a Steam inventory.
class SteamItem {
  const SteamItem({
    required this.marketHashName,
    required this.imageId,
    required this.quantity,
    this.wear,
    this.price,
  });

  final String marketHashName;
  final String imageId;
  final int quantity;
  final double? wear;
  final double? price;

  CounterStrikeVariant get variant =>
      CounterStrikeVariant.parse(marketHashName);

  double get value => (price ?? 0) * quantity;

  SteamItem copyWith({int? quantity, double? price}) => SteamItem(
    marketHashName: marketHashName,
    imageId: imageId,
    quantity: quantity ?? this.quantity,
    wear: wear,
    price: price ?? this.price,
  );
}

extension SteamItems on Iterable<SteamItem> {
  List<SteamItem> withoutTracked(List<CounterStrikeEntry> entries) => [
    for (final item in this)
      if (item.quantity - _trackedQuantity(item, entries) case final quantity
          when quantity > 0)
        item.copyWith(quantity: quantity),
  ];

  int _trackedQuantity(SteamItem item, List<CounterStrikeEntry> entries) =>
      entries
          .where(
            (entry) =>
                entry.marketHashName == item.marketHashName ||
                entry.variant.isMissingExterior &&
                    entry.variant.name == item.variant.name,
          )
          .map((entry) => entry.quantity)
          .sum;
}

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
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

typedef SteamSync = ({
  List<SteamItem> added,
  List<CounterStrikeEntry> updated,
  List<CounterStrikeEntry> removed,
  List<SteamItem> unpriced,
});

extension SteamSyncX on SteamSync {
  static const _largeChange = 100;

  /// Worth a confirmation, in euros added and removed. Items without a market
  /// price count for their purchase price.
  bool get isLarge =>
      added.map((item) => item.value).sum +
          removed
              .map(
                (entry) =>
                    max(entry.currentValue, entry.purchaseValue ?? 0) *
                    entry.quantity,
              )
              .sum >=
      _largeChange;
}

extension SteamItems on Iterable<SteamItem> {
  /// What makes [entries] match the inventory. Purchases already filled in are
  /// kept, and new items are added from a total of [minimumValue].
  SteamSync syncWith(
    List<CounterStrikeEntry> entries, {
    required int minimumValue,
  }) {
    final added = <SteamItem>[];
    final updated = <CounterStrikeEntry>[];
    final removed = <CounterStrikeEntry>[];
    final untracked = [...entries];
    final unpriced = <SteamItem>[];

    for (final item in this) {
      final tracked = [
        ...untracked.where((e) => e.marketHashName == item.marketHashName),
        ...untracked.where(
          (e) =>
              e.variant.isMissingExterior &&
              e.variant.name == item.variant.name,
        ),
      ];
      var missing = item.quantity;

      for (final entry in tracked) {
        if (missing == 0) break;
        final quantity = min(entry.quantity, missing);
        missing -= quantity;
        untracked.remove(entry);
        if (quantity < entry.quantity) {
          removed.add(entry.copyWith(quantity: entry.quantity - quantity));
        }
        updated.add(
          entry.copyWith(
            marketHashName: item.marketHashName,
            quantity: quantity,
            // Counted for another name.
            listingsUpdate: item.marketHashName == entry.marketHashName
                ? const .absent()
                : const Value(null),
            listings: item.marketHashName == entry.marketHashName
                ? const .absent()
                : const Value(null),
            wear: Value(item.wear ?? entry.wear),
            currentValue: item.price,
            lastUpdate: Value(item.price == null ? entry.lastUpdate : .now()),
          ),
        );
      }

      if (missing == 0) continue;
      final rest = item.copyWith(
        quantity: missing,
        price: item.price ?? tracked.firstOrNull?.currentValue,
      );
      if (rest.price == null) {
        unpriced.add(rest);
      } else if (tracked.isNotEmpty || item.value >= minimumValue) {
        added.add(rest);
      }
    }

    return (
      added: added,
      updated: updated,
      removed: removed + untracked,
      unpriced: unpriced,
    );
  }
}

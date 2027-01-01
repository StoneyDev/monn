import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/utils/formula.dart';

part 'counter_strike_item.g.dart';

const _statTrak = 'StatTrak™ ';

enum CounterStrikeCategory {
  knives,
  gloves,
  rifles,
  pistols,
  smgs,
  heavy,
  equipment,
  cases,
  capsules,
}

enum CounterStrikeExterior {
  factoryNew('Factory New', .07),
  minimalWear('Minimal Wear', .15),
  fieldTested('Field-Tested', .38),
  wellWorn('Well-Worn', .45),
  battleScarred('Battle-Scarred', 1);

  const CounterStrikeExterior(this.label, this.maxFloat);

  final String label;
  final double maxFloat;

  static CounterStrikeExterior? fromFloat(double float) =>
      values.firstWhereOrNull((exterior) => float < exterior.maxFloat);
}

@JsonSerializable()
class CounterStrikeItem {
  const CounterStrikeItem({
    required this.name,
    required this.imageId,
    required this.category,
    this.exteriors = const [],
    this.hasStatTrak = false,
  });

  factory CounterStrikeItem.fromJson(Map<String, dynamic> json) =>
      _$CounterStrikeItemFromJson(json);

  final String name;
  final String imageId;
  final CounterStrikeCategory category;
  final List<CounterStrikeExterior> exteriors;
  final bool hasStatTrak;

  Map<String, dynamic> toJson() => _$CounterStrikeItemToJson(this);

  /// Ignores case and punctuation, so "ak47 blood" finds "AK-47 | Bloodsport".
  bool matches(String query) {
    final name = _searchable(this.name);
    return query.split(' ').every((word) => name.contains(_searchable(word)));
  }

  static String _searchable(String text) =>
      text.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}

enum CounterStrikeDemand { rare, high, medium, low }

/// An item as sold on the Steam market, identified by its `market_hash_name`.
class CounterStrikeVariant {
  const CounterStrikeVariant({
    required this.name,
    this.exterior,
    this.isStatTrak = false,
  });

  factory CounterStrikeVariant.parse(String marketHashName) {
    final exterior = CounterStrikeExterior.values.firstWhereOrNull(
      (exterior) => marketHashName.endsWith(' (${exterior.label})'),
    );

    final name = exterior == null
        ? marketHashName
        : marketHashName.replaceFirst(' (${exterior.label})', '');

    return CounterStrikeVariant(
      name: name.replaceFirst(_statTrak, ''),
      exterior: exterior,
      isStatTrak: marketHashName.contains(_statTrak),
    );
  }

  final String name;
  final CounterStrikeExterior? exterior;
  final bool isStatTrak;

  String get marketHashName {
    final star = name.startsWith('★ ') ? '★ ' : '';
    final suffix = exterior != null ? ' (${exterior!.label})' : '';
    return '$star${isStatTrak ? _statTrak : ''}'
        '${name.substring(star.length)}$suffix';
  }

  /// "Redline" for "StatTrak™ AK-47 | Redline".
  String get title => name.split(' | ').last;

  /// "StatTrak™ AK-47" for "StatTrak™ AK-47 | Redline".
  String get weapon {
    final [...weapon, _] = name.split(' | ');
    return [if (isStatTrak) _statTrak.trim(), ...weapon].join(' ');
  }

  /// Skins saved before v6 without a float have no exterior, hence no price.
  bool get isMissingExterior =>
      exterior == null &&
      name.contains(' | ') &&
      !name.startsWith('Autograph Capsule');
}

extension CounterStrikeEntryX on CounterStrikeEntry {
  CounterStrikeVariant get variant =>
      CounterStrikeVariant.parse(marketHashName);

  double get totalValue => currentValue * quantity;

  double? get totalPurchase => switch (purchaseValue) {
    final value? => value * quantity,
    null => null,
  };

  double? get gainRate => switch (purchaseValue) {
    final value? => totalReturnRate(
      initialValue: value,
      finalValue: currentValue,
    ),
    null => null,
  };

  /// Price of the last 7 days against the last 30, in percent.
  double? get priceTrend => switch (monthPrice) {
    final price? when _hasEnoughSales => totalReturnRate(
      initialValue: price,
      finalValue: currentValue,
    ),
    _ => null,
  };

  /// Sales of the last 7 days against the pace of the last 30, in percent.
  double? get demandTrend => switch ((weekSales, monthSales)) {
    (final week?, final month?) when _hasEnoughSales => totalReturnRate(
      initialValue: month * 7 / 30,
      finalValue: week.toDouble(),
    ),
    _ => null,
  };

  /// Days it would take to sell every copy at the pace of the last 30 days.
  double? get stockDays => switch ((listings, monthSales)) {
    (_?, 0) => double.infinity,
    (final listings?, final sales?) => listings * 30 / sales,
    _ => null,
  };

  CounterStrikeDemand? get demand {
    final days = stockDays;
    if (days == null) return null;

    return switch (days) {
      // Few sales say nothing about an item that is hardly ever for sale.
      _ when listings! <= 10 => .rare,
      <= 30 => .high,
      <= 90 => .medium,
      _ => .low,
    };
  }

  /// A couple of sales says nothing about a trend.
  bool get _hasEnoughSales => (weekSales ?? 0) >= 5;

  /// Items imported from Steam come without their purchase.
  bool get isIncomplete =>
      purchaseValue == null || boughtAt == null || variant.isMissingExterior;
}

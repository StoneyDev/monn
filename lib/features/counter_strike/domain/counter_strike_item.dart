import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:monn/shared/local/database.dart';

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

  /// Skins saved before v6 without a float have no exterior, hence no price.
  bool get isMissingExterior =>
      exterior == null &&
      name.contains(' | ') &&
      !name.startsWith('Autograph Capsule');
}

extension CounterStrikeEntryX on CounterStrikeEntry {
  CounterStrikeVariant get variant =>
      CounterStrikeVariant.parse(marketHashName);

  /// Items imported from Steam come without their purchase.
  bool get isMissingPurchase => purchaseValue == null || boughtAt == null;
}

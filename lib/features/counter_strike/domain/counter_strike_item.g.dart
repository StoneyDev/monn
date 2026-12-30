// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_strike_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CounterStrikeItem _$CounterStrikeItemFromJson(Map<String, dynamic> json) =>
    CounterStrikeItem(
      name: json['name'] as String,
      imageUrl: json['image_url'] as String,
      category: $enumDecode(_$CounterStrikeCategoryEnumMap, json['category']),
      exteriors:
          (json['exteriors'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$CounterStrikeExteriorEnumMap, e))
              .toList() ??
          const [],
      hasStatTrak: json['has_stat_trak'] as bool? ?? false,
    );

Map<String, dynamic> _$CounterStrikeItemToJson(CounterStrikeItem instance) =>
    <String, dynamic>{
      'name': instance.name,
      'image_url': instance.imageUrl,
      'category': _$CounterStrikeCategoryEnumMap[instance.category]!,
      'exteriors': instance.exteriors
          .map((e) => _$CounterStrikeExteriorEnumMap[e]!)
          .toList(),
      'has_stat_trak': instance.hasStatTrak,
    };

const _$CounterStrikeCategoryEnumMap = {
  CounterStrikeCategory.knives: 'knives',
  CounterStrikeCategory.gloves: 'gloves',
  CounterStrikeCategory.rifles: 'rifles',
  CounterStrikeCategory.pistols: 'pistols',
  CounterStrikeCategory.smgs: 'smgs',
  CounterStrikeCategory.heavy: 'heavy',
  CounterStrikeCategory.equipment: 'equipment',
  CounterStrikeCategory.cases: 'cases',
  CounterStrikeCategory.capsules: 'capsules',
};

const _$CounterStrikeExteriorEnumMap = {
  CounterStrikeExterior.factoryNew: 'factoryNew',
  CounterStrikeExterior.minimalWear: 'minimalWear',
  CounterStrikeExterior.fieldTested: 'fieldTested',
  CounterStrikeExterior.wellWorn: 'wellWorn',
  CounterStrikeExterior.battleScarred: 'battleScarred',
};

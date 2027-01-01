// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skinport_sales.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkinportSales _$SkinportSalesFromJson(Map<String, dynamic> json) =>
    SkinportSales(
      marketHashName: json['market_hash_name'] as String,
      last7Days: SkinportPeriod.fromJson(
        json['last_7_days'] as Map<String, dynamic>,
      ),
      last30Days: SkinportPeriod.fromJson(
        json['last_30_days'] as Map<String, dynamic>,
      ),
      last90Days: SkinportPeriod.fromJson(
        json['last_90_days'] as Map<String, dynamic>,
      ),
      version: json['version'] as String?,
    );

SkinportPeriod _$SkinportPeriodFromJson(Map<String, dynamic> json) =>
    SkinportPeriod(
      median: (json['median'] as num?)?.toDouble(),
      volume: (json['volume'] as num?)?.toInt() ?? 0,
    );

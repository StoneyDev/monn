import 'package:json_annotation/json_annotation.dart';

part 'skinport_sales.g.dart';

@JsonSerializable(createToJson: false)
class SkinportSales {
  const SkinportSales({
    required this.marketHashName,
    required this.last7Days,
    required this.last30Days,
    required this.last90Days,
    this.version,
  });

  factory SkinportSales.fromJson(Map<String, dynamic> json) =>
      _$SkinportSalesFromJson(json);

  final String marketHashName;

  /// Doppler phase: these knives have one price per phase, under one name.
  final String? version;

  @JsonKey(name: 'last_7_days')
  final SkinportPeriod last7Days;
  @JsonKey(name: 'last_30_days')
  final SkinportPeriod last30Days;
  @JsonKey(name: 'last_90_days')
  final SkinportPeriod last90Days;

  double? get price =>
      last7Days.median ?? last30Days.median ?? last90Days.median;
}

@JsonSerializable(createToJson: false)
class SkinportPeriod {
  const SkinportPeriod({this.median, this.volume = 0});

  factory SkinportPeriod.fromJson(Map<String, dynamic> json) =>
      _$SkinportPeriodFromJson(json);

  final double? median;

  /// Number of sales.
  final int volume;
}

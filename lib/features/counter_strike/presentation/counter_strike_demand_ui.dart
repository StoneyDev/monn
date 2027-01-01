import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/generated/locale_keys.g.dart';

extension CounterStrikeDemandUI on CounterStrikeDemand {
  String get localeKey => switch (this) {
    .rare => LocaleKeys.counter_strike_demand_rare,
    .high => LocaleKeys.counter_strike_demand_high,
    .medium => LocaleKeys.counter_strike_demand_medium,
    .low => LocaleKeys.counter_strike_demand_low,
  };
}

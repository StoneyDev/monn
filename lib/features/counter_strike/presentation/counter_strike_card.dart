import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_change.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/utils/app_colors.dart';

class CounterStrikeCard extends StatelessWidget {
  const CounterStrikeCard({
    required this.entry,
    required this.detail,
    required this.onTap,
    super.key,
  });

  final CounterStrikeEntry entry;
  final Widget detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final variant = entry.variant;
    final titleStyle = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: .w900);
    final description = [
      if (variant.weapon.isNotEmpty) variant.weapon,
      ?variant.exterior?.label,
      if (entry.quantity > 1)
        '${entry.quantity} × ${entry.currentValue.simpleCurrency(locale)}',
    ];

    return MonnCard(
      padding: const .all(20),
      onTap: onTap,
      child: Column(
        spacing: 16,
        children: [
          FractionallySizedBox(
            widthFactor: .62,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: CounterStrikeImage(entry.imageId),
            ),
          ),
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 2,
                  children: [
                    Text(
                      variant.title,
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: titleStyle,
                    ),
                    if (description.isNotEmpty)
                      Text(
                        // Lines only break between two parts.
                        description
                            .map((part) => part.replaceAll(' ', '\u00A0'))
                            .join(' · '),
                        style: const TextStyle(color: AppColors.lightGray),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: .end,
                spacing: 2,
                children: [
                  Text(
                    entry.totalValue.simpleCurrency(locale),
                    style: titleStyle,
                  ),
                  detail,
                ],
              ),
            ],
          ),
          if (entry.weekSales case final weekSales?) ...[
            const Divider(),
            Row(
              crossAxisAlignment: .start,
              spacing: 12,
              children: [
                Expanded(
                  child: _Trend(
                    label: context.tr(LocaleKeys.counter_strike_price_trend),
                    trend: entry.priceTrend,
                  ),
                ),
                Expanded(
                  child: _Trend(
                    label: context.tr(LocaleKeys.counter_strike_week_demand),
                    value: context.plural(
                      LocaleKeys.counter_strike_sales,
                      weekSales,
                    ),
                    trend: entry.demandTrend,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.label, required this.trend, this.value});

  final String label;
  final String? value;
  final double? trend;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .start,
    spacing: 2,
    children: [
      Text(label, style: const TextStyle(color: AppColors.lightGray)),
      Wrap(
        spacing: 8,
        children: [
          if (value case final value?)
            Text(value, style: const TextStyle(fontWeight: .bold)),
          if (trend case final trend?)
            CounterStrikeChange(trend)
          else if (value == null)
            Text(
              context.tr(LocaleKeys.counter_strike_few_sales),
              style: const TextStyle(fontWeight: .bold),
            ),
        ],
      ),
    ],
  );
}

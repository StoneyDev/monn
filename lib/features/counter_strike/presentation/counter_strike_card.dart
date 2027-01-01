import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/utils/app_colors.dart';

class CounterStrikeCard extends StatelessWidget {
  const CounterStrikeCard({
    required this.variant,
    required this.imageId,
    required this.quantity,
    required this.price,
    required this.onTap,
    this.change,
    this.footer,
    this.trailing,
    super.key,
  });

  final CounterStrikeVariant variant;
  final String imageId;
  final int quantity;
  final double? price;
  final VoidCallback onTap;
  final Widget? change;
  final Widget? footer;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();
    final details = [
      if (variant.isStatTrak) 'StatTrak™',
      ?variant.exterior?.label,
      if (price case final price? when quantity > 1)
        '$quantity × ${price.simpleCurrency(locale)}',
    ];

    return MonnCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          SizedBox(
            width: 96,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: CounterStrikeImage(imageId),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 8,
              children: [
                Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      variant.name,
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: .bold,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details.join(' · '),
                        style: const TextStyle(color: AppColors.lightGray),
                      ),
                  ],
                ),
                if (price case final price?)
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: .center,
                    children: [
                      Text(
                        (price * quantity).simpleCurrency(locale),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: .w900,
                        ),
                      ),
                      ?change,
                    ],
                  ),
                ?footer,
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

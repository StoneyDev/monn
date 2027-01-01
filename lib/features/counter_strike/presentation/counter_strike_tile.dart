import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/utils/app_colors.dart';

/// Shows [tiles] in a single card.
class CounterStrikeTileGroup extends StatelessWidget {
  const CounterStrikeTileGroup(this.tiles, {super.key});

  final List<CounterStrikeTile> tiles;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, tile) in tiles.indexed)
        _GroupedTile(
          tile,
          isFirst: index == 0,
          isLast: index == tiles.length - 1,
        ),
    ],
  );
}

/// A [CounterStrikeTileGroup] that only builds its visible tiles.
class SliverCounterStrikeTileGroup extends StatelessWidget {
  const SliverCounterStrikeTileGroup(this.tiles, {super.key});

  final List<CounterStrikeTile> tiles;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: tiles.length,
    itemBuilder: (_, index) => _GroupedTile(
      tiles[index],
      isFirst: index == 0,
      isLast: index == tiles.length - 1,
    ),
  );
}

class _GroupedTile extends StatelessWidget {
  const _GroupedTile(this.tile, {required this.isFirst, required this.isLast});

  final CounterStrikeTile tile;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    borderRadius: .vertical(
      top: isFirst ? const .circular(24) : .zero,
      bottom: isLast ? const .circular(24) : .zero,
    ),
    clipBehavior: .antiAlias,
    child: Column(
      children: [if (!isFirst) const Divider(indent: 16, endIndent: 16), tile],
    ),
  );
}

class CounterStrikeTile extends StatelessWidget {
  const CounterStrikeTile({
    required this.variant,
    required this.imageId,
    required this.quantity,
    required this.price,
    required this.onTap,
    this.detail,
    this.footer,
    this.trailing,
    super.key,
  });

  final CounterStrikeVariant variant;
  final String imageId;
  final int quantity;
  final double? price;
  final VoidCallback onTap;
  final Widget? detail;
  final Widget? footer;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final titleMedium = Theme.of(context).textTheme.titleMedium;
    final description = switch (price) {
      final price? when quantity > 1 =>
        '$quantity × ${price.simpleCurrency(locale)}',
      _ => variant.weapon,
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const .all(16),
        child: Row(
          spacing: 12,
          children: [
            SizedBox(
              width: 64,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: CounterStrikeImage(imageId),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: [
                  Row(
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
                              style: titleMedium?.copyWith(fontWeight: .bold),
                            ),
                            if (description.isNotEmpty)
                              Text(
                                description,
                                maxLines: 1,
                                overflow: .ellipsis,
                                style: const TextStyle(
                                  color: AppColors.lightGray,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: .end,
                        spacing: 2,
                        children: [
                          if (price case final price?)
                            Text(
                              (price * quantity).simpleCurrency(locale),
                              style: titleMedium?.copyWith(fontWeight: .w900),
                            ),
                          ?detail,
                        ],
                      ),
                    ],
                  ),
                  ?footer,
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_catalog_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/shared/widgets/monn_snack_bar.dart';
import 'package:monn/utils/global_theme_data.dart';

/// Pops the chosen [CounterStrikeItem].
class CounterStrikePickerScreen extends ConsumerStatefulWidget {
  const CounterStrikePickerScreen({super.key});

  @override
  ConsumerState<CounterStrikePickerScreen> createState() =>
      _CounterStrikePickerScreenState();
}

class _CounterStrikePickerScreenState
    extends ConsumerState<CounterStrikePickerScreen> {
  String query = '';
  CounterStrikeCategory? category;

  Future<void> _refresh() async {
    try {
      await ref.read(counterStrikeCatalogRepositoryProvider).refresh();
      if (mounted) ref.invalidate(getCounterStrikeCatalogProvider);
    } on DioException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        MonnSnackBar.error(message: context.tr(LocaleKeys.common_api_error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(getCounterStrikeCatalogProvider);

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr(LocaleKeys.counter_strike_pick_item),
      ),
      body: Column(
        spacing: 12,
        children: [
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: TextField(
              autocorrect: false,
              textInputAction: .search,
              onChanged: (value) => setState(() => query = value),
              decoration: GlobalThemeData.inputDecoration(context).copyWith(
                hintText: context.tr(LocaleKeys.counter_strike_search),
                prefixIcon: Padding(
                  padding: const .all(16),
                  child: iconoir.Search(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          _CategoryChips(
            selected: category,
            onSelected: (value) => setState(() => category = value),
          ),
          Expanded(
            child: switch (catalog) {
              AsyncValue(:final value?) => RefreshIndicator(
                onRefresh: _refresh,
                child: _ItemGrid([
                  for (final item in value)
                    if ((category == null || item.category == category) &&
                        item.matches(query))
                      item,
                ]),
              ),
              AsyncError() => Center(
                child: Column(
                  mainAxisSize: .min,
                  spacing: 8,
                  children: [
                    Text(context.tr(LocaleKeys.counter_strike_catalog_error)),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(getCounterStrikeCatalogProvider),
                      child: Text(context.tr(LocaleKeys.button_retry)),
                    ),
                  ],
                ),
              ),
              _ => const Center(
                child: RepaintBoundary(child: CircularProgressIndicator()),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final CounterStrikeCategory? selected;
  final void Function(CounterStrikeCategory?) onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: .horizontal,
    padding: const .symmetric(horizontal: 16),
    child: Row(
      spacing: 8,
      children: [
        for (final category in [null, ...CounterStrikeCategory.values])
          ChoiceChip(
            showCheckmark: false,
            selected: category == selected,
            onSelected: (_) => onSelected(category),
            label: Text(
              context.tr(switch (category) {
                null => LocaleKeys.counter_strike_category_all,
                .knives => LocaleKeys.counter_strike_category_knives,
                .gloves => LocaleKeys.counter_strike_category_gloves,
                .rifles => LocaleKeys.counter_strike_category_rifles,
                .pistols => LocaleKeys.counter_strike_category_pistols,
                .smgs => LocaleKeys.counter_strike_category_smgs,
                .heavy => LocaleKeys.counter_strike_category_heavy,
                .equipment => LocaleKeys.counter_strike_category_equipment,
                .cases => LocaleKeys.counter_strike_category_cases,
                .capsules => LocaleKeys.counter_strike_category_capsules,
              }),
            ),
          ),
      ],
    ),
  );
}

class _ItemGrid extends StatelessWidget {
  const _ItemGrid(this.items);

  final List<CounterStrikeItem> items;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    keyboardDismissBehavior: .onDrag,
    slivers: [
      if (items.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(context.tr(LocaleKeys.counter_strike_no_results)),
          ),
        )
      else
        SliverPadding(
          padding: .fromLTRB(
            16,
            4,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverGrid.builder(
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemBuilder: (_, index) => _ItemCard(items[index]),
          ),
        ),
    ],
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.item);

  final CounterStrikeItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final [...weapon, title] = item.name.split(' | ');

    return MonnCard(
      padding: const .all(12),
      onTap: () => Navigator.pop(context, item),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(child: CounterStrikeImage(item.imageUrl)),
          if (weapon.isNotEmpty)
            Text(
              weapon.join(' | '),
              maxLines: 1,
              overflow: .ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          Text(
            title,
            maxLines: 2,
            overflow: .ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: .w700),
          ),
        ],
      ),
    );
  }
}

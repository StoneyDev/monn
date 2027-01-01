import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_sort.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/add_counter_strike_screen.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/controllers/counter_strike_form_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_card.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_change.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_demand_ui.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_screen/controllers/compact_view_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_tile.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/steam_import_screen.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/extensions/date_ui.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/extensions/string_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_snack_bar.dart';
import 'package:monn/utils/app_colors.dart';

class CounterStrikeScreen extends ConsumerStatefulWidget {
  const CounterStrikeScreen({super.key});

  @override
  ConsumerState<CounterStrikeScreen> createState() =>
      _CounterStrikeScreenState();
}

class _CounterStrikeScreenState extends ConsumerState<CounterStrikeScreen> {
  @override
  void initState() {
    super.initState();
    // The dashboard keeps the last refresh alive.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(refreshCounterStrikePricesProvider).isLoading) return;
      ref.invalidate(refreshCounterStrikePricesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Prices the items that were just added when coming back to this screen.
    ref
      ..watch(refreshCounterStrikePricesProvider)
      ..listen(refreshCounterStrikePricesProvider, (_, refresh) {
        if (refresh.isLoading || !refresh.hasError) return;
        ScaffoldMessenger.of(context).showSnackBar(
          MonnSnackBar.error(
            message: context.tr(LocaleKeys.counter_strike_refresh_error),
          ),
        );
      });
    final locale = context.locale.toString();
    final counterStrikes = ref.watch(watchCounterStrikesProvider);
    final isCompact = ref.watch(compactViewControllerProvider).value;
    final report = ref.watch(
      watchPayoutReportCounterStrikeProvider.select((data) => data.value),
    );

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr('savings.${SavingsType.csKnives.name.toSnakeCase()}'),
        actions: [
          if (isCompact != null)
            IconButton(
              tooltip: context.tr(
                isCompact
                    ? LocaleKeys.counter_strike_large_view
                    : LocaleKeys.counter_strike_compact_view,
              ),
              icon: isCompact
                  ? iconoir.MediaImage(
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : iconoir.List(color: Theme.of(context).colorScheme.primary),
              onPressed: () => ref
                  .read(compactViewControllerProvider.notifier)
                  .save(isCompact: !isCompact),
            ),
          IconButton(
            tooltip: context.tr(LocaleKeys.counter_strike_steam_import),
            icon: iconoir.Download(
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () => context.push<void>(const SteamImportScreen()),
          ),
        ],
      ),
      floatingActionButton: IconButton.filled(
        icon: iconoir.Plus(color: Theme.of(context).colorScheme.onPrimary),
        onPressed: () async {
          ref.invalidate(counterStrikeFormControllerProvider);
          await context.push<void>(const AddCounterStrikeScreen());
        },
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            (report?.finalAmount ?? 0).simpleCurrency(locale),
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          OutlinedButton(
            onPressed: null,
            child: Text(
              (report?.totalNetProfit ?? 0).simpleCurrency(locale),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.lightGray),
            ),
          ),
          const SizedBox(height: 32),
          Divider(color: Theme.of(context).colorScheme.outline, height: 0),
          switch (counterStrikes) {
            AsyncData(:final value) when isCompact != null => Expanded(
              child: _Items(value, isCompact: isCompact),
            ),
            AsyncError(:final error) => Text(
              'Error: $error',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            _ => const Center(
              child: RepaintBoundary(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

class _Items extends ConsumerStatefulWidget {
  const _Items(this.entries, {required this.isCompact});

  final List<CounterStrikeEntry> entries;
  final bool isCompact;

  @override
  ConsumerState<_Items> createState() => _ItemsState();
}

class _ItemsState extends ConsumerState<_Items> {
  CounterStrikeSort selectedSort = .currentValue;

  Future<void> _edit(CounterStrikeEntry entry) async {
    ref.read(counterStrikeFormControllerProvider.notifier).edit(entry);
    await context.push<void>(AddCounterStrikeScreen(entry: entry));
  }

  @override
  Widget build(BuildContext context) {
    final incompleteCount = widget.entries.where((e) => e.isIncomplete).length;
    // Back to the whole list once everything is filled in.
    final sort = selectedSort == .incomplete && incompleteCount == 0
        ? CounterStrikeSort.currentValue
        : selectedSort;
    final entries = sort.apply(widget.entries);

    return CustomScrollView(
      scrollCacheExtent: const .pixels(250),
      slivers: [
        SliverToBoxAdapter(
          child: _SortChips(
            selected: sort,
            incompleteCount: incompleteCount,
            onSelected: (sort) => setState(() => selectedSort = sort),
          ),
        ),
        SliverPadding(
          padding: const .fromLTRB(16, 0, 16, 96),
          sliver: widget.isCompact
              ? SliverCounterStrikeTileGroup([
                  for (final entry in entries)
                    CounterStrikeTile(
                      variant: entry.variant,
                      imageId: entry.imageId,
                      quantity: entry.quantity,
                      price: entry.currentValue,
                      detail: _Detail(entry, sort: sort),
                      footer: entry.demand == null
                          ? null
                          : _Market(entry, sort: sort),
                      onTap: () => _edit(entry),
                    ),
                ])
              : SliverList.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (_, index) => CounterStrikeCard(
                    entry: entries[index],
                    detail: _Detail(entries[index], sort: sort),
                    onTap: () => _edit(entries[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SortChips extends StatelessWidget {
  const _SortChips({
    required this.selected,
    required this.incompleteCount,
    required this.onSelected,
  });

  final CounterStrikeSort selected;
  final int incompleteCount;
  final void Function(CounterStrikeSort) onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: .horizontal,
    padding: const .all(16),
    child: Row(
      spacing: 8,
      children: [
        for (final sort in CounterStrikeSort.values)
          if (sort != .incomplete || incompleteCount > 0)
            ChoiceChip(
              showCheckmark: false,
              selected: sort == selected,
              onSelected: (_) => onSelected(sort),
              label: Text(switch (sort) {
                .currentValue => context.tr(
                  LocaleKeys.counter_strike_sort_current_value,
                ),
                .purchaseValue => context.tr(
                  LocaleKeys.counter_strike_sort_purchase_value,
                ),
                .gain => context.tr(LocaleKeys.counter_strike_sort_gain),
                .priceTrend => context.tr(
                  LocaleKeys.counter_strike_price_trend,
                ),
                .demand => context.tr(LocaleKeys.counter_strike_sort_demand),
                .boughtAt => context.tr(
                  LocaleKeys.counter_strike_sort_bought_at,
                ),
                .incomplete =>
                  '${context.tr(LocaleKeys.counter_strike_to_complete)} '
                      '($incompleteCount)',
              }),
            ),
      ],
    ),
  );
}

/// What [sort] is about, or what the entry is missing.
class _Detail extends StatelessWidget {
  const _Detail(this.entry, {required this.sort});

  final CounterStrikeEntry entry;
  final CounterStrikeSort sort;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    const style = TextStyle(color: AppColors.lightGray);

    return switch (entry) {
      CounterStrikeEntry(:final stockDays?) when sort == .demand => Text(
        stockDays.isFinite
            ? context.tr(
                LocaleKeys.counter_strike_stock_days,
                args: ['${stockDays.ceil()}'],
              )
            : context.plural(LocaleKeys.counter_strike_sales, 0),
        style: style,
      ),
      CounterStrikeEntry(isIncomplete: true) => const _Warning(
        LocaleKeys.counter_strike_to_complete,
      ),
      CounterStrikeEntry(:final totalPurchase?) when sort == .purchaseValue =>
        Text(
          context.tr(
            LocaleKeys.counter_strike_bought,
            args: [totalPurchase.simpleCurrency(locale)],
          ),
          style: style,
        ),
      CounterStrikeEntry(:final boughtAt?) when sort == .boughtAt => Text(
        boughtAt.slashFormat(locale),
        style: style,
      ),
      CounterStrikeEntry(:final totalGain?, lastUpdate: _?) => Text(
        '${totalGain > 0 ? '+' : ''}${totalGain.simpleCurrency(locale)}',
        style: TextStyle(
          color: totalGain.isNegative
              ? context.negativeColor
              : context.positiveColor,
          fontWeight: .bold,
        ),
      ),
      _ => const _Warning(LocaleKeys.counter_strike_no_price),
    };
  }
}

class _Market extends StatelessWidget {
  const _Market(this.entry, {required this.sort});

  final CounterStrikeEntry entry;
  final CounterStrikeSort sort;

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.decimalPattern(context.locale.toString());
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.lightGray);

    return Wrap(
      spacing: 16,
      children: [
        if (sort == .priceTrend)
          Row(
            mainAxisSize: .min,
            spacing: 4,
            children: [
              Text(context.tr(LocaleKeys.counter_strike_price), style: style),
              if (entry.priceTrend case final trend?)
                CounterStrikeChange(trend, isSmall: true)
              else
                Text('–', style: style),
            ],
          ),
        if (entry case CounterStrikeEntry(
          :final demand?,
          :final listings?,
        )) ...[
          Row(
            mainAxisSize: .min,
            spacing: 4,
            children: [
              Text(context.tr(demand.localeKey), style: style),
              if (entry.demandTrend case final trend?)
                CounterStrikeChange(trend, isSmall: true),
            ],
          ),
          Text(
            context.tr(
              LocaleKeys.counter_strike_listings,
              args: [numberFormat.format(listings)],
            ),
            style: style,
          ),
        ],
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.localeKey);

  final String localeKey;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: 4,
    children: [
      iconoir.WarningTriangle(
        color: Theme.of(context).colorScheme.primary,
        height: 16,
        width: 16,
      ),
      Text(context.tr(localeKey), style: const TextStyle(fontWeight: .bold)),
    ],
  );
}

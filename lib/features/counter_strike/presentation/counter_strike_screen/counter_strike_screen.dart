import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/add_counter_strike_screen.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/controllers/counter_strike_form_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/steam_import_screen.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/extensions/date_ui.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/extensions/string_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/utils/app_colors.dart';
import 'package:monn/utils/formula.dart';

class CounterStrikeScreen extends ConsumerWidget {
  const CounterStrikeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Prices the items that were just added when coming back to this screen.
    ref.watch(refreshCounterStrikePricesProvider);
    final locale = context.locale.toString();
    final counterStrikes = ref.watch(watchCounterStrikesProvider);
    final report = ref.watch(
      watchPayoutReportCounterStrikeProvider.select((data) => data.value),
    );

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr('savings.${SavingsType.csKnives.name.toSnakeCase()}'),
        actions: [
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
            AsyncData(:final value) => Expanded(
              child: ListView.separated(
                scrollCacheExtent: const .pixels(250),
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
                itemBuilder: (_, index) => _CounterStrikeItem(value[index]),
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemCount: value.length,
              ),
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

class _CounterStrikeItem extends ConsumerWidget {
  const _CounterStrikeItem(this.data);

  final CounterStrikeEntry data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale.toString();
    final variant = data.variant;
    final details = [
      if (variant.isStatTrak) 'StatTrak™',
      ?variant.exterior?.label,
      if (data.wear case final wear?) '$wear',
    ];

    return MonnCard(
      child: Column(
        children: [
          Row(
            children: [
              Badge.count(
                count: int.parse('${data.quantity}'),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: SizedBox(
                  width: 80,
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: CounterStrikeImage(data.imageId),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      variant.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details.join(' · '),
                        style: const TextStyle(color: AppColors.lightGray),
                      ),
                    Row(
                      children: [
                        Text(
                          data.purchaseValue.simpleCurrency(locale),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(width: 4),
                        if (data.currentValue > data.purchaseValue)
                          iconoir.ArrowUpCircleSolid(
                            color: context.positiveColor,
                            height: 16,
                            width: 16,
                          )
                        else if (data.currentValue < data.purchaseValue)
                          iconoir.ArrowDownCircleSolid(
                            color: context.negativeColor,
                            height: 16,
                            width: 16,
                          ),
                        const SizedBox(width: 4),
                        percentageValue(context),
                      ],
                    ),
                    Text(
                      context.tr(
                        LocaleKeys.common_bought_on,
                        args: [data.boughtAt.slashFormat(locale)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.lightGray),
                    ),
                    Text(
                      switch (data.lastUpdate) {
                        _ when variant.isMissingExterior => context.tr(
                          LocaleKeys.counter_strike_wear_to_specify,
                        ),
                        final lastUpdate? => context.tr(
                          LocaleKeys.common_price_and_purchase_date,
                          args: [
                            data.currentValue.simpleCurrency(locale),
                            lastUpdate.slashFormat(locale),
                          ],
                        ),
                        null => context.tr(LocaleKeys.counter_strike_no_price),
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.lightGray),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () async {
        ref.read(counterStrikeFormControllerProvider.notifier).edit(data);
        await context.push<void>(AddCounterStrikeScreen(entry: data));
      },
    );
  }

  Widget percentageValue(BuildContext context) {
    final purchaseValue = data.purchaseValue;
    final currentValue = data.currentValue;
    final change = totalReturnRate(
      initialValue: purchaseValue,
      finalValue: currentValue,
    );

    return Text(
      '${change.abs().toStringAsFixed(2)}%',
      style: TextStyle(
        color: change.isNegative
            ? context.negativeColor
            : context.positiveColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

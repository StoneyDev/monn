import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/add_counter_strike_screen.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/controllers/counter_strike_form_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/controllers/steam_import_controller.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/shared/widgets/fields/monn_field_number.dart';
import 'package:monn/shared/widgets/fields/monn_field_text.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/utils/app_colors.dart';

class SteamImportScreen extends ConsumerStatefulWidget {
  const SteamImportScreen({super.key});

  @override
  ConsumerState<SteamImportScreen> createState() => _SteamImportScreenState();
}

class _SteamImportScreenState extends ConsumerState<SteamImportScreen> {
  String? editedUsername;
  double minimumValue = 10;

  @override
  Widget build(BuildContext context) {
    final savedUsername = ref.watch(steamUsernameControllerProvider).value;
    final items = ref.watch(getSteamItemsProvider);

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr(LocaleKeys.counter_strike_steam_import),
      ),
      body: ListView(
        padding: const .all(16),
        children: [
          if (savedUsername != null)
            MonnFieldText(
              label: context.tr(LocaleKeys.counter_strike_steam_username),
              initialValue: savedUsername,
              onChanged: (username) => editedUsername = username,
              textInputAction: .next,
            ),
          const SizedBox(height: 16),
          MonnFieldNumber<double>(
            label: context.tr(LocaleKeys.counter_strike_minimum_value),
            suffix: '€',
            initialValue: '10',
            onChanged: (value) =>
                setState(() => minimumValue = double.tryParse(value) ?? 0),
            textInputAction: .done,
          ),
          const SizedBox(height: 24),
          switch (items) {
            AsyncValue(isLoading: true) => const Center(
              child: RepaintBoundary(child: CircularProgressIndicator()),
            ),
            AsyncData(:final value?) => _SteamItems(
              value,
              minimumValue: minimumValue,
            ),
            AsyncError(:final error) => Text(
              context.tr(switch (error) {
                DioException(response: Response(statusCode: 403)) =>
                  LocaleKeys.counter_strike_steam_private,
                DioException(response: Response(statusCode: 429)) =>
                  LocaleKeys.counter_strike_steam_rate_limit,
                FormatException() => LocaleKeys.counter_strike_steam_not_found,
                _ => LocaleKeys.common_api_error,
              }),
              textAlign: .center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            _ => const SizedBox.shrink(),
          },
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const .all(16),
          child: MonnButton(
            text: context.tr(LocaleKeys.button_search),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              if (editedUsername case final username?) {
                await ref
                    .read(steamUsernameControllerProvider.notifier)
                    .save(username.trim());
              }
              if (context.mounted) ref.invalidate(getSteamItemsProvider);
            },
          ),
        ),
      ),
    );
  }
}

class _SteamItems extends ConsumerWidget {
  const _SteamItems(this.items, {required this.minimumValue});

  final List<SteamItem> items;
  final double minimumValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(watchCounterStrikesProvider).value;
    if (entries == null) return const SizedBox.shrink();

    final untracked = items.withoutTracked(entries);
    final valuable = [
      for (final item in untracked)
        if (item.price != null && item.value >= minimumValue) item,
    ];
    final unpriced = [
      for (final item in untracked)
        if (item.price == null) item,
    ];

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        if (valuable.isEmpty)
          Text(
            context.tr(LocaleKeys.counter_strike_nothing_to_import),
            textAlign: .center,
            style: const TextStyle(color: AppColors.lightGray),
          ),
        for (final item in valuable) _SteamItemCard(item),
        if (unpriced.isNotEmpty)
          Padding(
            padding: const .only(left: 16, top: 8),
            child: Text(
              context.tr(LocaleKeys.counter_strike_unknown_price),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.lightGray,
                fontWeight: .w600,
              ),
            ),
          ),
        for (final item in unpriced) _SteamItemCard(item),
      ],
    );
  }
}

class _SteamItemCard extends ConsumerWidget {
  const _SteamItemCard(this.item);

  final SteamItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();
    final variant = item.variant;
    final details = [
      if (variant.isStatTrak) 'StatTrak™',
      ?variant.exterior?.label,
      if (item.price case final price? when item.quantity > 1)
        '${item.quantity} × ${price.simpleCurrency(locale)}',
    ];

    return MonnCard(
      onTap: () async {
        ref.read(counterStrikeFormControllerProvider.notifier).prefill(item);
        await context.push<void>(const AddCounterStrikeScreen());
      },
      child: Row(
        spacing: 16,
        children: [
          SizedBox(
            width: 72,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: CounterStrikeImage(item.imageId),
            ),
          ),
          Expanded(
            child: Column(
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
                if (item.price != null)
                  Text(
                    item.value.simpleCurrency(locale),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: .w900,
                    ),
                  ),
              ],
            ),
          ),
          iconoir.Plus(color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

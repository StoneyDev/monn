import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/data/steam_repository.dart';
import 'package:monn/features/counter_strike/domain/steam_item.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/add_counter_strike_screen.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/controllers/counter_strike_form_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_tile.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/controllers/steam_import_controller.dart';
import 'package:monn/features/counter_strike/presentation/steam_import_screen/steam_sync_dialog.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/widgets/fields/monn_field_number.dart';
import 'package:monn/shared/widgets/fields/monn_field_text.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:monn/shared/widgets/monn_snack_bar.dart';
import 'package:monn/utils/app_colors.dart';

class SteamImportScreen extends ConsumerStatefulWidget {
  const SteamImportScreen({super.key});

  @override
  ConsumerState<SteamImportScreen> createState() => _SteamImportScreenState();
}

class _SteamImportScreenState extends ConsumerState<SteamImportScreen> {
  String? editedUsername;
  int? editedMinimumValue;

  Future<void> _saveSettings() async {
    final controller = ref.read(steamSettingsControllerProvider.notifier);
    final settings = await ref.read(steamSettingsControllerProvider.future);
    await controller.save((
      username: editedUsername ?? settings.username,
      minimumValue: editedMinimumValue ?? settings.minimumValue,
    ));
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    await _saveSettings();
    if (mounted) ref.invalidate(getSteamItemsProvider);
  }

  Future<void> _import(SteamSync sync) async {
    if (sync.isLarge) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => SteamSyncDialog(sync),
      );
      if (!mounted || confirmed != true) return;
    }

    final repository = ref.read(counterStrikeRepositoryProvider);
    await _saveSettings();
    final result = await AsyncValue.guard(() => repository.applySync(sync));
    if (!mounted) return;
    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        MonnSnackBar.error(
          message: context.tr(LocaleKeys.counter_strike_save_error),
        ),
      );
      return;
    }

    ref.invalidate(refreshCounterStrikePricesProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      MonnSnackBar.success(
        message: context.tr(
          LocaleKeys.counter_strike_synced,
          args: ['${sync.added.length}', '${sync.removed.length}'],
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(steamSettingsControllerProvider).value;
    final items = ref.watch(getSteamItemsProvider);
    final entries = ref.watch(watchCounterStrikesProvider).value;
    final isSearched =
        !items.isLoading &&
        (editedUsername == null || editedUsername == settings?.username);
    // An empty inventory never replaces the tracked items, nor does the
    // previous one, which a failed search still holds.
    final sync = switch (items) {
      AsyncData(:final value?)
          when isSearched &&
              value.isNotEmpty &&
              entries != null &&
              settings != null =>
        value.syncWith(
          entries,
          minimumValue: editedMinimumValue ?? settings.minimumValue,
        ),
      _ => null,
    };

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr(LocaleKeys.counter_strike_steam_import),
      ),
      body: ListView(
        padding: const .all(16),
        children: [
          if (settings != null) ...[
            MonnFieldText(
              label: context.tr(LocaleKeys.counter_strike_steam_username),
              initialValue: settings.username,
              onChanged: (username) =>
                  setState(() => editedUsername = username.trim()),
              textInputAction: .next,
            ),
            const SizedBox(height: 16),
            MonnFieldNumber<int>(
              label: context.tr(LocaleKeys.counter_strike_minimum_value),
              suffix: '€',
              initialValue: '${settings.minimumValue}',
              onChanged: (value) =>
                  setState(() => editedMinimumValue = int.tryParse(value) ?? 0),
              textInputAction: .done,
            ),
          ],
          const SizedBox(height: 24),
          switch (items) {
            AsyncValue(isLoading: true) => const Center(
              child: RepaintBoundary(child: CircularProgressIndicator()),
            ),
            _ when sync != null => _SteamItems(sync),
            AsyncData(value: []) => Text(
              context.tr(LocaleKeys.counter_strike_nothing_to_import),
              textAlign: .center,
              style: const TextStyle(color: AppColors.lightGray),
            ),
            AsyncError(:final error) => Text(
              context.tr(switch (error) {
                DioException(response: Response(statusCode: 403)) =>
                  LocaleKeys.counter_strike_steam_private,
                DioException(response: Response(statusCode: 429)) =>
                  LocaleKeys.counter_strike_steam_rate_limit,
                FormatException() => LocaleKeys.counter_strike_steam_not_found,
                SteamInventoryTooLarge() =>
                  LocaleKeys.counter_strike_steam_too_large,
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
            text: context.tr(
              sync == null
                  ? LocaleKeys.button_search
                  : LocaleKeys.counter_strike_import_all,
            ),
            onPressed: () => sync == null ? _search() : _import(sync),
          ),
        ),
      ),
    );
  }
}

class _SteamItems extends ConsumerWidget {
  const _SteamItems(this.sync);

  final SteamSync sync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:added, :unpriced, updated: _, removed: _) = sync;

    CounterStrikeTile tile(SteamItem item) => CounterStrikeTile(
      variant: item.variant,
      imageId: item.imageId,
      quantity: item.quantity,
      price: item.price,
      trailing: iconoir.Plus(color: Theme.of(context).colorScheme.primary),
      onTap: () async {
        ref.read(counterStrikeFormControllerProvider.notifier).prefill(item);
        await context.push<void>(const AddCounterStrikeScreen());
      },
    );

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        if (added.isEmpty)
          Text(
            context.tr(LocaleKeys.counter_strike_nothing_to_import),
            textAlign: .center,
            style: const TextStyle(color: AppColors.lightGray),
          )
        else
          CounterStrikeTileGroup([...added.map(tile)]),
        if (unpriced.isNotEmpty) ...[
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
          CounterStrikeTileGroup([...unpriced.map(tile)]),
        ],
      ],
    );
  }
}

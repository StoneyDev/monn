import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconoir_flutter/iconoir_flutter.dart' as iconoir;
import 'package:monn/features/counter_strike/data/counter_strike_catalog_repository.dart';
import 'package:monn/features/counter_strike/data/skinport_repository.dart';
import 'package:monn/features/counter_strike/domain/counter_strike_item.dart';
import 'package:monn/features/counter_strike/presentation/add_counter_strike_screen/controllers/counter_strike_form_controller.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_image.dart';
import 'package:monn/features/counter_strike/presentation/counter_strike_picker_screen/counter_strike_picker_screen.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/widgets/fields/monn_field_date.dart';
import 'package:monn/shared/widgets/fields/monn_field_number.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:monn/shared/widgets/monn_card.dart';
import 'package:monn/shared/widgets/monn_snack_bar.dart';
import 'package:monn/utils/app_colors.dart';

class AddCounterStrikeScreen extends ConsumerStatefulWidget {
  const AddCounterStrikeScreen({this.entry, super.key});

  final CounterStrikeEntry? entry;

  @override
  ConsumerState<AddCounterStrikeScreen> createState() =>
      _AddCounterStrikeScreenState();
}

class _AddCounterStrikeScreenState
    extends ConsumerState<AddCounterStrikeScreen> {
  final formKey = GlobalKey<FormState>();
  bool isSubmitted = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final formNotifier = ref.read(counterStrikeFormControllerProvider.notifier);
    final (:name, :imageId, :exterior, :isStatTrak) = ref.watch(
      counterStrikeFormControllerProvider.select(
        (form) => (
          name: form.name,
          imageId: form.imageId,
          exterior: form.exterior,
          isStatTrak: form.isStatTrak,
        ),
      ),
    );
    // Also loads the catalog before the picker opens.
    final item = ref
        .watch(getCounterStrikeCatalogProvider)
        .value
        ?.firstWhereOrNull((item) => item.name == name);
    final hasExteriors = item?.exteriors.isNotEmpty ?? false;
    final isItemValid = name.isNotEmpty && (!hasExteriors || exterior != null);

    return Scaffold(
      appBar: MonnAppBar(
        title: context.tr(LocaleKeys.common_purchasing_tracking),
      ),
      body: SingleChildScrollView(
        padding: const .all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              _ItemField(
                name: name,
                imageId: imageId,
                onTap: () async {
                  final item = await context.push<CounterStrikeItem>(
                    const CounterStrikePickerScreen(),
                    fullscreenDialog: true,
                  );
                  if (item != null) formNotifier.pick(item);
                },
              ),
              if (item?.hasStatTrak ?? false)
                _StatTrakField(
                  isStatTrak: isStatTrak,
                  onChanged: (isStatTrak) =>
                      formNotifier.set(isStatTrak: isStatTrak),
                ),
              if (item != null && hasExteriors)
                MonnFieldNumber<double>(
                  // Not to be mistaken for the price field when it appears.
                  key: const ValueKey('wear'),
                  label: [
                    context.tr(LocaleKeys.common_wear),
                    ?exterior?.label,
                  ].join(' · '),
                  initialValue: ref
                      .read(counterStrikeFormControllerProvider)
                      .wear,
                  onChanged: (wear) => formNotifier.setWear(item, wear),
                  textInputAction: .next,
                ),
              if (isSubmitted && !isItemValid)
                Text(
                  context.tr(
                    name.isEmpty
                        ? LocaleKeys.counter_strike_item_required
                        : LocaleKeys.counter_strike_wear_required,
                  ),
                  textAlign: .center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              MonnFieldNumber<double>(
                label: context.tr(LocaleKeys.common_purchase_price),
                suffix: '€',
                required: true,
                initialValue: entry?.purchaseValue?.toString(),
                onChanged: (purchaseValue) =>
                    formNotifier.set(purchaseValue: purchaseValue),
                textInputAction: .next,
              ),
              if (entry != null)
                MonnFieldNumber<double>(
                  label: context.tr(LocaleKeys.common_current_price),
                  suffix: '€',
                  required: true,
                  initialValue: entry.currentValue.toString(),
                  onChanged: (currentValue) =>
                      formNotifier.set(currentValue: currentValue),
                  textInputAction: .next,
                ),
              MonnFieldDate(
                label: context.tr(LocaleKeys.common_bought_on, args: ['']),
                required: true,
                initialValue: entry?.boughtAt,
                onChanged: (boughtAt) => formNotifier.set(boughtAt: boughtAt),
              ),
              MonnFieldNumber<int>(
                label: context.tr(LocaleKeys.common_quantity),
                required: true,
                initialValue: ref
                    .read(counterStrikeFormControllerProvider)
                    .quantity,
                onChanged: (quantity) => formNotifier.set(quantity: quantity),
                textInputAction: .done,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const .all(16),
          child: MonnButton(
            text: context.tr(LocaleKeys.button_validate),
            onPressed: () async {
              setState(() => isSubmitted = true);
              final isFormValid = formKey.currentState?.validate() ?? false;
              if (!isFormValid || !isItemValid) return;

              final success = await formNotifier.submit();
              if (!context.mounted) return;
              if (!success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  MonnSnackBar.error(
                    message: context.tr(LocaleKeys.counter_strike_save_error),
                  ),
                );
                return;
              }

              ref
                ..invalidate(counterStrikeFormControllerProvider)
                ..invalidate(refreshCounterStrikePricesProvider);
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }
}

class _ItemField extends StatelessWidget {
  const _ItemField({
    required this.name,
    required this.imageId,
    required this.onTap,
  });

  final String name;
  final String imageId;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEmpty = name.isEmpty;

    return MonnCard(
      onTap: onTap,
      child: Column(
        spacing: 12,
        children: [
          FractionallySizedBox(
            widthFactor: isEmpty ? .2 : .6,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: isEmpty
                  ? iconoir.MediaImagePlus(color: theme.colorScheme.primary)
                  : CounterStrikeImage(imageId),
            ),
          ),
          Text(
            isEmpty ? context.tr(LocaleKeys.counter_strike_pick_item) : name,
            textAlign: .center,
            style: theme.textTheme.titleLarge,
          ),
          if (!isEmpty)
            Text(
              context.tr(LocaleKeys.counter_strike_change_item),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTrakField extends StatelessWidget {
  const _StatTrakField({required this.isStatTrak, required this.onChanged});

  final bool isStatTrak;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const .only(left: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'StatTrak™',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.lightGray,
                fontWeight: .w600,
              ),
            ),
          ),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            selected: {isStatTrak},
            onSelectionChanged: (selection) => onChanged(selection.single),
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: theme.colorScheme.primary,
              selectedForegroundColor: theme.colorScheme.onPrimary,
            ),
            segments: [
              ButtonSegment(
                value: true,
                label: Text(context.tr(LocaleKeys.common_yes)),
              ),
              ButtonSegment(
                value: false,
                label: Text(context.tr(LocaleKeys.common_no)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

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
    final (:name, :imageUrl, :exterior, :isStatTrak) = ref.watch(
      counterStrikeFormControllerProvider.select(
        (form) => (
          name: form.name,
          imageUrl: form.imageUrl,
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
                imageUrl: imageUrl,
                onTap: () async {
                  final item = await context.push<CounterStrikeItem>(
                    const CounterStrikePickerScreen(),
                    fullscreenDialog: true,
                  );
                  if (item != null) formNotifier.pick(item);
                },
              ),
              if (item != null && (hasExteriors || item.hasStatTrak))
                _VariantField(
                  item: item,
                  exterior: exterior,
                  isStatTrak: isStatTrak,
                  onChanged: formNotifier.set,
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
              if (item != null && hasExteriors)
                MonnFieldNumber<double>(
                  label: context.tr(LocaleKeys.counter_strike_float),
                  initialValue: entry?.wear?.toString(),
                  onChanged: (wear) => formNotifier.setWear(item, wear),
                  textInputAction: .next,
                ),
              MonnFieldNumber<double>(
                label: context.tr(LocaleKeys.common_purchase_price),
                suffix: '€',
                required: true,
                initialValue: entry?.purchaseValue.toString(),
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
                initialValue: '${entry?.quantity ?? 1}',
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
              if (!context.mounted || !success) return;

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
    required this.imageUrl,
    required this.onTap,
  });

  final String name;
  final String imageUrl;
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
                  : CounterStrikeImage(imageUrl),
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

class _VariantField extends StatelessWidget {
  const _VariantField({
    required this.item,
    required this.exterior,
    required this.isStatTrak,
    required this.onChanged,
  });

  final CounterStrikeItem item;
  final CounterStrikeExterior? exterior;
  final bool isStatTrak;
  final void Function({CounterStrikeExterior? exterior, bool? isStatTrak})
  onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Wrap(
        alignment: .center,
        spacing: 8,
        children: [
          for (final value in item.exteriors)
            ChoiceChip(
              showCheckmark: false,
              label: Text(value.label),
              selected: value == exterior,
              onSelected: (_) => onChanged(exterior: value),
            ),
        ],
      ),
      if (item.hasStatTrak)
        FilterChip(
          label: const Text('StatTrak™'),
          selected: isStatTrak,
          onSelected: (value) => onChanged(isStatTrak: value),
        ),
    ],
  );
}

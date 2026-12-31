import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monn/features/expenses/presentation/edit_budget_screen/controllers/budget_form_controller.dart';
import 'package:monn/generated/locale_keys.g.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/widgets/fields/monn_field_number.dart';
import 'package:monn/shared/widgets/monn_app_bar.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:monn/shared/widgets/monn_error.dart';
import 'package:monn/utils/app_colors.dart';

class EditBudgetScreen extends ConsumerStatefulWidget {
  const EditBudgetScreen({super.key});

  @override
  ConsumerState<EditBudgetScreen> createState() => _EditBudgetScreenState();
}

class _EditBudgetScreenState extends ConsumerState<EditBudgetScreen> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(budgetFormControllerProvider);
    final notifier = ref.read(budgetFormControllerProvider.notifier);

    return Scaffold(
      appBar: MonnAppBar(title: context.tr(LocaleKeys.expenses_edit_budget)),
      body: switch (formState) {
        AsyncData(:final value) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          child: Form(
            key: formKey,
            child: Column(
              spacing: 24,
              children: [
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_revenue),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_freelance),
                      value: value.freelanceIncome,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(freelanceIncome: amount),
                      ),
                    ),
                  ],
                ),
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_housing),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_rent),
                      value: value.rent,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(rent: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_electricity),
                      value: value.electricity,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(electricity: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_gas),
                      value: value.gas,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(gas: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_water),
                      value: value.water,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(water: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_internet),
                      value: value.internet,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(internet: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_home_insurance),
                      value: value.homeInsurance,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(homeInsurance: amount),
                      ),
                    ),
                  ],
                ),
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_transport),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_public_transport),
                      value: value.publicTransport,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(publicTransport: amount),
                      ),
                    ),
                  ],
                ),
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_food),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_groceries),
                      value: value.groceries,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(groceries: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_restaurants),
                      value: value.restaurants,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(restaurants: amount),
                      ),
                    ),
                  ],
                ),
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_health),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_health_insurance),
                      value: value.healthInsurance,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(healthInsurance: amount),
                      ),
                    ),
                  ],
                ),
                _BudgetSection(
                  title: context.tr(LocaleKeys.expenses_subscriptions),
                  fields: [
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_phone),
                      value: value.phone,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(phone: amount),
                      ),
                    ),
                    _BudgetField(
                      label: context.tr(LocaleKeys.expenses_ai),
                      value: value.ai,
                      textInputAction: .done,
                      onChanged: (amount) => notifier.edit(
                        (budget) => budget.copyWith(ai: amount),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        AsyncError(:final error) => Center(
          child: MonnError(message: error.toString()),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: formState.hasValue
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MonnButton(
                  text: context.tr(LocaleKeys.button_validate),
                  onPressed: _submit,
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final success = await ref
        .read(budgetFormControllerProvider.notifier)
        .submit();

    if (!mounted) return;
    if (!success) return context.showSaveError();

    ref.invalidate(budgetFormControllerProvider);
    Navigator.pop(context);
  }
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection({required this.title, required this.fields});

  final String title;
  final List<_BudgetField> fields;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .only(top: 8),
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: 24,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.lightGray,
            fontWeight: .w600,
            letterSpacing: 1.2,
          ),
        ),
        ...fields,
      ],
    ),
  );
}

class _BudgetField extends StatelessWidget {
  const _BudgetField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.textInputAction,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => MonnFieldNumber<double>(
    label: label,
    initialValue: value == 0 ? null : '$value',
    suffix: '€',
    textInputAction: textInputAction,
    onChanged: (amount) => onChanged(double.tryParse(amount) ?? 0),
  );
}

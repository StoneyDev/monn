import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monn/features/portfolio/data/savings_repository.dart';
import 'package:monn/features/portfolio/presentation/start_amount_screen.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/extensions/context_ui.dart';
import 'package:monn/shared/extensions/double_ui.dart';
import 'package:monn/utils/app_colors.dart';

class StartAmountButton extends ConsumerWidget {
  const StartAmountButton(this.type, {super.key});

  final SavingsType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale.toString();

    return switch (ref.watch(watchSavingProvider(type: type))) {
      AsyncData(:final value) => OutlinedButton(
        onPressed: () => context.push<void>(
          fullscreenDialog: true,
          StartAmountScreen(type: type, initialValue: value?.startAmount ?? 0),
        ),
        child: Text(
          (value?.startAmount ?? 0).simpleCurrency(locale),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.lightGray),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

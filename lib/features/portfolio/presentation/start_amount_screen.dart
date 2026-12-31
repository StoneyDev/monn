import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monn/features/amount/presentation/amount_screen.dart';
import 'package:monn/features/portfolio/data/savings_repository.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/extensions/context_ui.dart';

class StartAmountScreen extends ConsumerStatefulWidget {
  const StartAmountScreen({
    required this.type,
    required this.initialValue,
    super.key,
  });

  final SavingsType type;
  final double initialValue;

  @override
  ConsumerState<StartAmountScreen> createState() => _StartAmountScreenState();
}

class _StartAmountScreenState extends ConsumerState<StartAmountScreen> {
  String _amount = '';

  @override
  Widget build(BuildContext context) => AmountScreen(
    initialValue: widget.initialValue,
    onChanged: (amount) => _amount = amount,
    onSubmit: _submit,
  );

  Future<void> _submit() async {
    final repository = ref.read(savingsRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repository.setSavingsStartAmount(widget.type, .parse(_amount)),
    );

    if (!mounted) return;
    if (result.hasError) return context.showSaveError();

    Navigator.pop(context);
  }
}

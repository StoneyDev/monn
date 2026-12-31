import 'package:monn/features/expenses/data/expenses_repository.dart';
import 'package:monn/shared/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budget_form_controller.g.dart';

@Riverpod(keepAlive: true)
class BudgetFormController extends _$BudgetFormController {
  @override
  Future<BudgetEntry> build() =>
      ref.read(expensesRepositoryProvider).getOrCreateBudget();

  void edit(BudgetEntry Function(BudgetEntry budget) change) =>
      state = state.whenData(change);

  Future<bool> submit() async {
    final repository = ref.read(expensesRepositoryProvider);
    final budget = state.value;

    if (budget == null) return false;

    final result = await AsyncValue.guard(() => repository.saveBudget(budget));

    if (!ref.mounted) return false;

    return !result.hasError;
  }
}

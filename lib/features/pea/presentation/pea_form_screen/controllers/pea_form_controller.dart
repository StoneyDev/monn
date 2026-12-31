import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monn/features/pea/data/pea_repository.dart';
import 'package:monn/shared/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pea_form_controller.g.dart';

typedef PeaForm = ({String equity, String costAverage, bool isDirty});

@Riverpod(keepAlive: true)
class PeaFormController extends _$PeaFormController {
  @override
  PeaForm build() {
    // Only the edited fields: a price refresh must not reset the draft.
    final (equity, costAverage) = ref.watch(
      getPeaProvider.select(
        (pea) => (pea.value?.equity, pea.value?.costAverage),
      ),
    );

    return (
      equity: '${equity ?? ''}',
      costAverage: '${costAverage ?? ''}',
      isDirty: false,
    );
  }

  void set({
    String? equity,
    int? initialEquity,
    String? costAverage,
    double? initialCostAverage,
  }) {
    final newEquity = equity ?? state.equity;
    final newCostAverage = costAverage ?? state.costAverage;

    final equityDirty =
        equity != null &&
        equity.isNotEmpty &&
        int.tryParse(equity) != initialEquity;
    final costDirty =
        costAverage != null &&
        costAverage.isNotEmpty &&
        double.tryParse(costAverage) != initialCostAverage;

    state = (
      equity: newEquity,
      costAverage: newCostAverage,
      isDirty: state.isDirty || equityDirty || costDirty,
    );
  }

  Future<bool> submit() async {
    final repository = ref.read(peaRepositoryProvider);

    final result = await AsyncValue.guard(
      () => repository.editPea(
        PeaEntriesCompanion(
          id: const Value(1),
          equity: Value(.parse(state.equity)),
          costAverage: Value(.parse(state.costAverage)),
        ),
      ),
    );

    if (!ref.mounted) return false;

    return !result.hasError;
  }
}

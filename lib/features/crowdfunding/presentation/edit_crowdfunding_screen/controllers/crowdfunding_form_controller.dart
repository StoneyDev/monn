import 'package:drift/drift.dart';
import 'package:monn/features/crowdfunding/data/crowdfunding_repository.dart';
import 'package:monn/shared/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'crowdfunding_form_controller.g.dart';

typedef CrowdfundingForm = ({
  String platformName,
  DateTime receivedAt,
  String brutProfit,
  String? taxPercentage,
  int? id,
});

@Riverpod(keepAlive: true)
class CrowdfundingFormController extends _$CrowdfundingFormController {
  @override
  CrowdfundingForm build() => (
    platformName: 'LPB',
    receivedAt: DateTime.now(),
    brutProfit: '',
    taxPercentage: '31.4',
    id: null,
  );

  void set({
    String? platformName,
    DateTime? receivedAt,
    String? brutProfit,
    String? taxPercentage,
    int? id,
    bool clearTax = false,
  }) {
    state = (
      platformName: platformName ?? state.platformName,
      receivedAt: receivedAt ?? state.receivedAt,
      brutProfit: brutProfit ?? state.brutProfit,
      taxPercentage: clearTax ? null : (taxPercentage ?? state.taxPercentage),
      id: id ?? state.id,
    );
  }

  Future<bool> submit() async {
    final repository = ref.read(crowdfundingRepositoryProvider);

    final result = await AsyncValue.guard(() {
      final brutProfit = double.parse(state.brutProfit);
      final isLoss = brutProfit.isNegative;
      final taxPercentage = isLoss || state.taxPercentage == null
          ? null
          : double.parse(state.taxPercentage!);
      final taxProfit = taxPercentage == null
          ? null
          : _round(brutProfit * taxPercentage / 100);

      return repository.editCrowdfunding(
        CrowdfundingEntriesCompanion(
          id: .absentIfNull(state.id),
          platformName: Value(state.platformName),
          receivedAt: Value(state.receivedAt),
          brutProfit: Value(brutProfit),
          // Explicit nulls clear the values of a gain edited into a loss.
          taxPercentage: Value(taxPercentage),
          taxProfit: Value(taxProfit),
          netProfit: Value(
            isLoss
                ? null
                : taxProfit == null
                ? brutProfit
                : _round(brutProfit - taxProfit),
          ),
        ),
      );
    });

    if (!ref.mounted) return false;

    return !result.hasError;
  }

  double _round(double value) => double.parse(value.toStringAsFixed(2));
}

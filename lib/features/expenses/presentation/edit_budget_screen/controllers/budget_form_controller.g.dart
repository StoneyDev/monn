// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BudgetFormController)
final budgetFormControllerProvider = BudgetFormControllerProvider._();

final class BudgetFormControllerProvider
    extends $AsyncNotifierProvider<BudgetFormController, BudgetEntry> {
  BudgetFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetFormControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetFormControllerHash();

  @$internal
  @override
  BudgetFormController create() => BudgetFormController();
}

String _$budgetFormControllerHash() =>
    r'943fc54921b06d5fecff67fa42775a223cb01529';

abstract class _$BudgetFormController extends $AsyncNotifier<BudgetEntry> {
  FutureOr<BudgetEntry> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BudgetEntry>, BudgetEntry>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BudgetEntry>, BudgetEntry>,
              AsyncValue<BudgetEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

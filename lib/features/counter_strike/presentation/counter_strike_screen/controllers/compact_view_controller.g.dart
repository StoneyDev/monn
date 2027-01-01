// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compact_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CompactViewController)
final compactViewControllerProvider = CompactViewControllerProvider._();

final class CompactViewControllerProvider
    extends $AsyncNotifierProvider<CompactViewController, bool> {
  CompactViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compactViewControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compactViewControllerHash();

  @$internal
  @override
  CompactViewController create() => CompactViewController();
}

String _$compactViewControllerHash() =>
    r'370f58fa785c94118491bfc348732dbd4b9cf1ee';

abstract class _$CompactViewController extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

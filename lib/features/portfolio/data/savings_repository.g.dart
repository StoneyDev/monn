// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(savingsRepository)
final savingsRepositoryProvider = SavingsRepositoryProvider._();

final class SavingsRepositoryProvider
    extends
        $FunctionalProvider<
          SavingsRepository,
          SavingsRepository,
          SavingsRepository
        >
    with $Provider<SavingsRepository> {
  SavingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SavingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SavingsRepository create(Ref ref) {
    return savingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavingsRepository>(value),
    );
  }
}

String _$savingsRepositoryHash() => r'a94e211295a2b5f5e1020429a0ff4f7905e249b5';

@ProviderFor(watchSavings)
final watchSavingsProvider = WatchSavingsProvider._();

final class WatchSavingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SavingsEntry>>,
          List<SavingsEntry>,
          Stream<List<SavingsEntry>>
        >
    with
        $FutureModifier<List<SavingsEntry>>,
        $StreamProvider<List<SavingsEntry>> {
  WatchSavingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchSavingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchSavingsHash();

  @$internal
  @override
  $StreamProviderElement<List<SavingsEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SavingsEntry>> create(Ref ref) {
    return watchSavings(ref);
  }
}

String _$watchSavingsHash() => r'758ecfefbd2d1032fdda62caf5ea6f93a43802f9';

@ProviderFor(watchSaving)
final watchSavingProvider = WatchSavingFamily._();

final class WatchSavingProvider
    extends
        $FunctionalProvider<
          AsyncValue<SavingsEntry?>,
          SavingsEntry?,
          Stream<SavingsEntry?>
        >
    with $FutureModifier<SavingsEntry?>, $StreamProvider<SavingsEntry?> {
  WatchSavingProvider._({
    required WatchSavingFamily super.from,
    required SavingsType super.argument,
  }) : super(
         retry: null,
         name: r'watchSavingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$watchSavingHash();

  @override
  String toString() {
    return r'watchSavingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SavingsEntry?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SavingsEntry?> create(Ref ref) {
    final argument = this.argument as SavingsType;
    return watchSaving(ref, type: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WatchSavingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchSavingHash() => r'f250feb78301e86c9261e5b78c732e0b8d58146e';

final class WatchSavingFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SavingsEntry?>, SavingsType> {
  WatchSavingFamily._()
    : super(
        retry: null,
        name: r'watchSavingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WatchSavingProvider call({required SavingsType type}) =>
      WatchSavingProvider._(argument: type, from: this);

  @override
  String toString() => r'watchSavingProvider';
}

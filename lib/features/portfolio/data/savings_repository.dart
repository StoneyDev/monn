import 'package:drift/drift.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'savings_repository.g.dart';

class SavingsRepository {
  const SavingsRepository(this._db);

  final AppDatabase _db;

  Stream<List<SavingsEntry>> watchSavings() =>
      _db.select(_db.savingsEntries).watch();

  Stream<SavingsEntry?> watchSaving(SavingsType type) =>
      _selectSaving(type).watchSingleOrNull();

  Future<void> setSavingsStartAmount(SavingsType type, double startAmount) {
    final saving = SavingsEntriesCompanion.insert(
      type: type.name,
      startAmount: Value(startAmount),
    );

    return _db
        .into(_db.savingsEntries)
        .insert(
          saving,
          onConflict: DoUpdate(
            (_) => saving,
            target: [_db.savingsEntries.type],
          ),
        );
  }

  Future<void> incrementSavingsStartAmount(
    SavingsType type,
    double delta,
  ) async {
    final existing = await _selectSaving(type).getSingleOrNull();
    await setSavingsStartAmount(type, (existing?.startAmount ?? 0) + delta);
  }

  SimpleSelectStatement<$SavingsEntriesTable, SavingsEntry> _selectSaving(
    SavingsType type,
  ) => _db.select(_db.savingsEntries)..where((t) => t.type.equals(type.name));
}

@Riverpod(keepAlive: true)
SavingsRepository savingsRepository(Ref ref) {
  return SavingsRepository(ref.watch(appDatabaseProvider));
}

@riverpod
Stream<List<SavingsEntry>> watchSavings(Ref ref) {
  final repository = ref.watch(savingsRepositoryProvider);
  return repository.watchSavings();
}

@riverpod
Stream<SavingsEntry?> watchSaving(Ref ref, {required SavingsType type}) {
  final repository = ref.watch(savingsRepositoryProvider);
  return repository.watchSaving(type);
}

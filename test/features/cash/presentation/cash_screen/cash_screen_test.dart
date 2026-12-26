import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/cash/data/cash_repository.dart';
import 'package:monn/features/cash/presentation/cash_screen/cash_screen.dart';
import 'package:monn/features/portfolio/data/savings_repository.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('should add a new entry when a previous edit was abandoned', (
    tester,
  ) async {
    // Arrange
    final db = AppDatabase(NativeDatabase.memory());
    await CashRepository(db, SavingsRepository(db)).editCash(
      const CashEntriesCompanion(label: Value('Livret'), value: Value(100)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: localizedApp(const CashScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Livret'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '50');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Coffre');
    await tester.enterText(find.byType(TextFormField).last, '5');
    await tester.tap(find.byType(MonnButton));
    await tester.pumpAndSettle();

    // Assert
    final rows = await db.select(db.cashEntries).get();
    expect(rows.map((row) => (row.label, row.value)), [
      ('Livret', 100),
      ('Coffre', 5),
    ]);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.close();
  });
}

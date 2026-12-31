import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:monn/features/portfolio/data/savings_repository.dart';
import 'package:monn/features/portfolio/presentation/start_amount_button.dart';
import 'package:monn/features/portfolio/presentation/start_amount_screen.dart';
import 'package:monn/shared/domain/savings.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/widgets/monn_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../test.mocks.dart';
import '../../../utils.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> submitAmount(
    WidgetTester tester,
    SavingsRepository repository,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [savingsRepositoryProvider.overrideWithValue(repository)],
        child: localizedApp(
          const Scaffold(body: StartAmountButton(SavingsType.crowdfunding)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1500');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MonnButton));
    await tester.pumpAndSettle();
  }

  testWidgets('should create the start amount when no savings row exists', (
    tester,
  ) async {
    // Arrange
    final db = AppDatabase(NativeDatabase.memory());

    // Act
    await submitAmount(tester, SavingsRepository(db));

    // Assert
    expect(find.textContaining(RegExp(r'1\s500')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('should stay open and show an error when saving fails', (
    tester,
  ) async {
    // Arrange
    final repository = MockSavingsRepository();
    when(repository.watchSaving(any)).thenAnswer((_) => Stream.value(null));
    when(repository.setSavingsStartAmount(any, any)).thenThrow(Exception());

    // Act
    await submitAmount(tester, repository);

    // Assert
    expect(find.byType(StartAmountScreen), findsOneWidget);
    expect(find.text("L'enregistrement a échoué"), findsOneWidget);
  });
}

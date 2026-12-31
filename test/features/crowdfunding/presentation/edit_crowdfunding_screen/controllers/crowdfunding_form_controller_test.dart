import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/features/crowdfunding/data/crowdfunding_repository.dart';
import 'package:monn/features/crowdfunding/presentation/edit_crowdfunding_screen/controllers/crowdfunding_form_controller.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/local_database.dart';

import '../../../../../utils.dart';

void main() {
  test('should clear net and tax when a gain is edited into a loss', () async {
    // Arrange
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = createContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    final receivedAt = DateTime(2026);
    await container
        .read(crowdfundingRepositoryProvider)
        .editCrowdfunding(
          CrowdfundingEntriesCompanion.insert(
            platformName: 'LPB',
            receivedAt: receivedAt,
            brutProfit: 100,
            netProfit: const Value(68.6),
            taxProfit: const Value(31.4),
            taxPercentage: const Value(31.4),
          ),
        );
    final controller =
        container.read(crowdfundingFormControllerProvider.notifier)..set(
          id: 1,
          platformName: 'LPB',
          receivedAt: receivedAt,
          brutProfit: '-50',
          taxPercentage: '31.4',
        );

    // Act
    await controller.submit();

    // Assert
    expect(
      await db.select(db.crowdfundingEntries).getSingle(),
      CrowdfundingEntry(
        id: 1,
        platformName: 'LPB',
        receivedAt: receivedAt,
        brutProfit: -50,
      ),
    );
  });
}

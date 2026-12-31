import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monn/shared/local/database.dart';
import 'package:monn/shared/local/legacy_counter_strike_items.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v5.dart' as v5;

void main() {
  late SchemaVerifier verifier;
  late bool previousMultipleDatabaseWarning;

  setUpAll(() {
    previousMultipleDatabaseWarning =
        driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases =
        previousMultipleDatabaseWarning;
  });

  test('migrates every historical schema to the current schema', () async {
    for (final fromVersion in GeneratedHelper.versions) {
      if (fromVersion == GeneratedHelper.versions.last) continue;

      final schema = await verifier.schemaAt(fromVersion);
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, GeneratedHelper.versions.last);
      await db.close();
    }
  });

  test('migrates crowdfunding social charges to full flat tax', () async {
    final schema = await verifier.schemaAt(2);
    final oldDb = v2.DatabaseAtV2(schema.newConnection());
    for (final rate in <double?>[17.2, 18.6, 30, 31.4, null]) {
      await oldDb
          .into(oldDb.crowdfundingEntries)
          .insert(
            v2.CrowdfundingEntriesCompanion.insert(
              platformName: 'LPB',
              receivedAt: DateTime(2026),
              brutProfit: 123.45,
              taxPercentage: Value(rate),
              taxProfit: Value(rate == null ? null : 20),
              netProfit: Value(rate == null ? 123.45 : 103.45),
            ),
          );
    }
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    addTearDown(oldDb.close);

    final entries = await db.select(db.crowdfundingEntries).get();
    expect(entries.map((e) => e.taxPercentage), [30, 31.4, 30, 31.4, null]);
    expect(entries.map((e) => e.taxProfit), [37.03, 38.76, 20, 20, null]);
    expect(entries.map((e) => e.netProfit), [
      86.42,
      84.69,
      103.45,
      103.45,
      123.45,
    ]);
  });

  test('preserves legacy losses during flat tax migration', () async {
    final schema = await verifier.schemaAt(2);
    final oldDb = v2.DatabaseAtV2(schema.newConnection());
    addTearDown(oldDb.close);
    await oldDb
        .into(oldDb.crowdfundingEntries)
        .insert(
          v2.CrowdfundingEntriesCompanion.insert(
            platformName: 'LPB',
            receivedAt: DateTime(2025),
            brutProfit: -100,
            taxPercentage: const Value(17.2),
            taxProfit: const Value(17.2),
            netProfit: const Value(82.8),
          ),
        );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final entry = await db.select(db.crowdfundingEntries).getSingle();
    expect(entry.brutProfit, -100);
    expect(entry.taxPercentage, 17.2);
    expect(entry.taxProfit, 17.2);
    expect(entry.netProfit, 82.8);
  });

  test('backfills missing crowdfunding dates during v1 to v2', () async {
    const legacyCrowdfunding = v1.CrowdfundingEntriesData(
      id: 1,
      brutProfit: 42,
      platformName: 'Legacy',
    );
    final expectedCrowdfunding = v2.CrowdfundingEntriesData(
      id: 1,
      brutProfit: 42,
      platformName: 'Legacy',
      receivedAt: DateTime.fromMillisecondsSinceEpoch(0),
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(oldDb.crowdfundingEntries, legacyCrowdfunding);
      },
      validateItems: (newDb) async {
        expect(
          await newDb.select(newDb.crowdfundingEntries).getSingle(),
          expectedCrowdfunding,
        );
      },
    );
  });

  test('should_keepItemsAndDeduceExterior_when_migratingToV6', () async {
    final schema = await verifier.schemaAt(5);
    final oldDb = v5.DatabaseAtV5(schema.newConnection());
    addTearDown(oldDb.close);
    const legacyItems = {
      'glock18RameseSReach': .2,
      'ursusFade': null,
      'prisma2Case': null,
    };
    for (final MapEntry(key: legacyId, value: wear) in legacyItems.entries) {
      await oldDb
          .into(oldDb.counterStrikeEntries)
          .insert(
            v5.CounterStrikeEntriesCompanion.insert(
              boughtAt: 0,
              lastUpdate: 0,
              imageId: legacyId,
              purchaseValue: 10,
              currentValue: 20,
              quantity: 3,
              wear: Value(wear),
            ),
          );
    }
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final entries = await db.select(db.counterStrikeEntries).get();

    expect(entries.map((entry) => entry.marketHashName), [
      "Glock-18 | Ramese's Reach (Field-Tested)",
      '★ Ursus Knife | Fade',
      'Prisma 2 Case',
    ]);
    expect(entries.map((entry) => entry.imageId), [
      for (final legacyId in legacyItems.keys)
        legacyCounterStrikeItems[legacyId]!.imageId,
    ]);
    expect(entries.map((entry) => entry.currentValue), [20, 20, 20]);
  });
}

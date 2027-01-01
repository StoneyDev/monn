import 'package:drift/drift.dart';
import 'package:monn/shared/local/database.steps.dart';
import 'package:monn/shared/local/legacy_counter_strike_items.dart';
import 'package:monn/shared/local/tables.dart';

part 'database.drift.dart';

@DriftDatabase(
  tables: [
    SavingsEntries,
    NetWorthSnapshots,
    CashEntries,
    CrowdfundingEntries,
    SavingsBookEntries,
    CounterStrikeEntries,
    PeaEntries,
    CtoEntries,
    PerEntries,
    LifeInsuranceEntries,
    FreelanceEntries,
    BudgetEntries,
    CryptocurrencyEntries,
    CryptocurrencyTransactionEntries,
    ReitEntries,
    ReitDividendEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.alterTable(
          TableMigration(
            schema.crowdfundingEntries,
            columnTransformer: {
              schema.crowdfundingEntries.receivedAt: coalesce([
                crowdfundingEntries.receivedAt,
                Constant(DateTime.fromMillisecondsSinceEpoch(0)),
              ]),
            },
          ),
        );
        await m.create(schema.cryptocurrencyTransactionCryptoDate);
        await m.create(schema.reitDividendReit);
      },
      from2To3: (m, schema) async {
        await customStatement('''
          UPDATE crowdfunding_entries
          SET tax_percentage = CASE tax_percentage
                WHEN 17.2 THEN 30.0 ELSE 31.4 END,
              tax_profit = ROUND(brut_profit * CASE tax_percentage
                WHEN 17.2 THEN 0.30 ELSE 0.314 END, 2),
              net_profit = ROUND(brut_profit - ROUND(brut_profit *
                CASE tax_percentage WHEN 17.2 THEN 0.30 ELSE 0.314 END, 2), 2)
          WHERE tax_percentage IN (17.2, 18.6) AND brut_profit >= 0
        ''');
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.netWorthSnapshots);
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.ctoEntries);
      },
      from5To6: (m, schema) async {
        final entries = schema.counterStrikeEntries;
        await m.alterTable(
          TableMigration(
            entries,
            columnTransformer: {
              entries.marketHashName: const CustomExpression('image_id'),
            },
          ),
        );
        for (final MapEntry(key: legacyId, value: item)
            in legacyCounterStrikeItems.entries) {
          await customStatement(
            '''
            UPDATE counter_strike_entries
            SET market_hash_name = ?1 || CASE
                  WHEN ?1 NOT LIKE '% | %' OR wear IS NULL
                    OR wear NOT BETWEEN 0 AND 1 THEN ''
                  WHEN wear < 0.07 THEN ' (Factory New)'
                  WHEN wear < 0.15 THEN ' (Minimal Wear)'
                  WHEN wear < 0.38 THEN ' (Field-Tested)'
                  WHEN wear < 0.45 THEN ' (Well-Worn)'
                  ELSE ' (Battle-Scarred)' END,
                image_id = ?2
            WHERE image_id = ?3
            ''',
            [item.name, item.imageId, legacyId],
          );
        }
      },
      from6To7: (m, schema) async {
        await m.alterTable(TableMigration(schema.counterStrikeEntries));
      },
      from7To8: (m, schema) async {
        final entries = schema.counterStrikeEntries;
        await m.addColumn(entries, entries.weekSales);
        await m.addColumn(entries, entries.monthSales);
        await m.addColumn(entries, entries.monthPrice);
      },
      from8To9: (m, schema) async {
        final entries = schema.counterStrikeEntries;
        await m.addColumn(entries, entries.listings);
        await m.addColumn(entries, entries.listingsUpdate);
      },
    ),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Accounts, AppMeta, Workspaces, Farms, Lands, Plots],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from == 1 && to >= 2) {
            await _migrateV1toV2(m);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

Future<void> _migrateV1toV2(Migrator m) async {
  final db = m.database as AppDatabase;
  final accountsTable = db.accounts;

  await m.addColumn(accountsTable, accountsTable.accountType);

  await m.database.customStatement(
    "UPDATE accounts SET account_type = 'individual' WHERE account_type IS NULL",
  );

  await m.database.customStatement(
    "ALTER TABLE accounts ADD CONSTRAINT accounts_account_type_check "
    "CHECK (account_type IN ('individual', 'organization'))",
  );

  await m.database.customStatement(
    "CREATE UNIQUE INDEX idx_accounts_is_default_organization_true "
    "ON accounts(id) WHERE is_default_organization = 1",
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final env = const String.fromEnvironment(
      'KRISHIKAROBAR_ENV',
      defaultValue: 'dev',
    );
    final dbName = 'krishikarobar_$env';
    return driftDatabase(
      name: dbName,
    );
  });
}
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
  // v1 schema: Accounts table has: id, mobileNumber, accountName, address, pinHash, pinSalt, createdAt, updatedAt
  // v2 schema: Adds accountType (with check), isDefaultOrganization (with default)

  // Cast to our database to access the accounts table
  final database = m.database as AppDatabase;
  final accountsTable = database.accounts;

  // Add accountType column with default value
  await m.addColumn(accountsTable, accountsTable.accountType);

  // Add isDefaultOrganization column with default
  await m.addColumn(accountsTable, accountsTable.isDefaultOrganization);

  // Update existing rows with default values for new columns
  await m.database.customStatement(
    "UPDATE accounts SET account_type = 'individual' WHERE account_type IS NULL",
  );
  await m.database.customStatement(
    "UPDATE accounts SET is_default_organization = 0 WHERE is_default_organization IS NULL",
  );

  // Add unique constraint on mobileNumber
  await m.database.customStatement(
    "CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_mobile_number_unique "
    "ON accounts(mobile_number)",
  );

  // Create partial unique index for is_default_organization = true
  // This enforces one-local-account-per-device policy
  await m.database.customStatement(
    "CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_is_default_org_unique "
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

    // Use driftDatabase with web options for web compilation
    // On native platforms, the web parameter is ignored
    return driftDatabase(
      name: dbName,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  });
}
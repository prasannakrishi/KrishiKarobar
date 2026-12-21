import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Accounts, AppMeta, Workspaces, Farms, Lands, Plots])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _migrateV2toV3(m);
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2 && to >= 2) {
        await _migrateV1toV2(m);
      }
      if (from < 3 && to >= 3) {
        await _migrateV2toV3(m);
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

Future<void> _migrateV2toV3(Migrator m) async {
  await m.database.customStatement('''
    CREATE TABLE financial_records (
      id TEXT NOT NULL PRIMARY KEY,
      workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
      record_type TEXT NOT NULL CHECK (record_type IN ('income', 'expense')),
      title TEXT NOT NULL,
      category_id TEXT NOT NULL,
      amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
      transaction_date INTEGER NOT NULL,
      party_id TEXT,
      site_id TEXT,
      season_id TEXT,
      quantity REAL,
      unit TEXT,
      rate_minor INTEGER,
      note TEXT,
      due_date INTEGER,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      deleted_at INTEGER
    )
  ''');
  await m.database.customStatement('''
    CREATE TABLE record_payments (
      id TEXT NOT NULL PRIMARY KEY,
      record_id TEXT NOT NULL REFERENCES financial_records(id) ON DELETE RESTRICT,
      amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
      payment_date INTEGER NOT NULL,
      method TEXT,
      reference TEXT,
      note TEXT,
      created_at INTEGER NOT NULL
    )
  ''');
  await m.database.customStatement(
    'CREATE INDEX idx_financial_records_workspace_date ON financial_records(workspace_id, transaction_date DESC, deleted_at)',
  );
  await m.database.customStatement(
    'CREATE INDEX idx_financial_records_workspace_type_date ON financial_records(workspace_id, record_type, transaction_date DESC, deleted_at)',
  );
  await m.database.customStatement(
    'CREATE INDEX idx_financial_records_party ON financial_records(party_id)',
  );
  await m.database.customStatement(
    'CREATE INDEX idx_record_payments_record_date ON record_payments(record_id, payment_date)',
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

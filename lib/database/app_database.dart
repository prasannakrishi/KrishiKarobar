import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Accounts, AppMeta, Workspaces, Farms, Lands, Plots])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createSitesTable();
      await _migrateV2toV3(m);
      await _createPartiesTables();
      await _createAttendanceTables();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2 && to >= 2) {
        await _migrateV1toV2(m);
      }
      if (from < 3 && to >= 3) {
        await _createSitesTable();
        await _migrateV2toV3(m);
      }
      if (from < 4 && to >= 4) {
        try {
          await customStatement('ALTER TABLE sites ADD COLUMN farm_number TEXT');
        } catch (_) {
          // Ignore if column already exists
        }
      }
      if (from < 5 && to >= 5) {
        await _createPartiesTables();
      }
      if (from < 6 && to >= 6) {
        await _createAttendanceTables();
      }
      if (from < 7 && to >= 7) {
        await _migrateV6toV7();
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createSitesTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS sites (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        site_code TEXT NOT NULL,
        name TEXT NOT NULL,
        farm_number TEXT,
        farm_types TEXT NOT NULL,
        area REAL NOT NULL CHECK (area > 0),
        area_unit TEXT NOT NULL,
        ownership TEXT NOT NULL CHECK (ownership IN ('Owned', 'Leased', 'Shared')),
        status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Inactive', 'Archived')),
        address TEXT,
        latitude REAL,
        longitude REAL,
        notes TEXT,
        cover_photo_path TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER,
        sync_status TEXT NOT NULL DEFAULT 'Pending' CHECK (sync_status IN ('Pending', 'Synced', 'Syncing', 'Conflict')),
        version INTEGER NOT NULL DEFAULT 1,
        UNIQUE(workspace_id, site_code)
      )
    ''');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_sites_workspace_created ON sites(workspace_id, created_at DESC)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_sites_workspace_name ON sites(workspace_id, name)');
  }

  Future<void> _createPartiesTables() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS parties (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT,
        notes TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'Pending' CHECK (sync_status IN ('Pending', 'Synced', 'Syncing', 'Conflict')),
        version INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS party_roles (
        party_id TEXT NOT NULL REFERENCES parties(id) ON DELETE CASCADE,
        role TEXT NOT NULL CHECK (role IN ('Customer', 'Supplier', 'Employee', 'Worker', 'Other')),
        PRIMARY KEY (party_id, role)
      )
    ''');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_parties_workspace_name ON parties(workspace_id, name COLLATE NOCASE)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_party_roles_role ON party_roles(role)');
  }

  /// Attendance data is kept in local SQLite so the core workflow remains
  /// available offline. Party IDs always reference the shared Party Master.
  Future<void> _createAttendanceTables() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS worker_settings (
        party_id TEXT NOT NULL PRIMARY KEY REFERENCES parties(id) ON DELETE RESTRICT,
        wage_type TEXT NOT NULL CHECK (wage_type IN (
          'daily_wage', 'enter_wage_each_day', 'attendance_only', 'quantity_rate'
        )),
        default_rate_minor INTEGER,
        rate_unit TEXT,
        standard_hours REAL,
        note TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS attendance_work_groups (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        contractor_party_id TEXT NOT NULL REFERENCES parties(id) ON DELETE RESTRICT,
        work_date INTEGER NOT NULL,
        description TEXT NOT NULL,
        quantity REAL NOT NULL CHECK (quantity > 0),
        unit TEXT NOT NULL,
        rate_minor INTEGER NOT NULL CHECK (rate_minor >= 0),
        total_amount_minor INTEGER NOT NULL CHECK (total_amount_minor >= 0),
        equally_divided INTEGER NOT NULL DEFAULT 0 CHECK (equally_divided IN (0, 1)),
        site_id TEXT,
        season_id TEXT,
        note TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS attendance_entries (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        party_id TEXT NOT NULL REFERENCES parties(id) ON DELETE RESTRICT,
        work_date INTEGER NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('present', 'half_day', 'absent')),
        wage_type TEXT NOT NULL CHECK (wage_type IN (
          'daily_wage', 'enter_wage_each_day', 'attendance_only', 'quantity_rate'
        )),
        work_group_id TEXT REFERENCES attendance_work_groups(id) ON DELETE RESTRICT,
        quantity REAL,
        unit TEXT,
        rate_minor INTEGER,
        amount_minor INTEGER NOT NULL DEFAULT 0 CHECK (amount_minor >= 0),
        check_in_at INTEGER,
        check_out_at INTEGER,
        break_minutes INTEGER NOT NULL DEFAULT 0 CHECK (break_minutes >= 0),
        site_id TEXT,
        season_id TEXT,
        note TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER,
        UNIQUE(workspace_id, party_id, work_date)
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS wage_payments (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        payable_party_id TEXT NOT NULL REFERENCES parties(id) ON DELETE RESTRICT,
        source_type TEXT NOT NULL CHECK (source_type IN ('attendance_entry', 'work_group')),
        source_id TEXT NOT NULL,
        amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
        payment_date INTEGER NOT NULL,
        method TEXT,
        reference TEXT,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_workspace_date ON attendance_entries(workspace_id, work_date DESC, deleted_at)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_party_date ON attendance_entries(party_id, work_date DESC)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_group ON attendance_entries(work_group_id)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_work_groups_workspace_date ON attendance_work_groups(workspace_id, work_date DESC, deleted_at)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_wage_payments_party_date ON wage_payments(payable_party_id, payment_date DESC)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_wage_payments_source ON wage_payments(source_type, source_id)');
  }


  /// Extends the attendance status constraint without discarding existing rows.
  Future<void> _migrateV6toV7() async {
    await customStatement('''
      CREATE TABLE attendance_entries_v7 (
        id TEXT NOT NULL PRIMARY KEY,
        workspace_id TEXT NOT NULL REFERENCES workspaces(id) ON DELETE RESTRICT,
        party_id TEXT NOT NULL REFERENCES parties(id) ON DELETE RESTRICT,
        work_date INTEGER NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('present', 'half_day', 'absent')),
        wage_type TEXT NOT NULL CHECK (wage_type IN (
          'daily_wage', 'enter_wage_each_day', 'attendance_only', 'quantity_rate'
        )),
        work_group_id TEXT REFERENCES attendance_work_groups(id) ON DELETE RESTRICT,
        quantity REAL,
        unit TEXT,
        rate_minor INTEGER,
        amount_minor INTEGER NOT NULL DEFAULT 0 CHECK (amount_minor >= 0),
        check_in_at INTEGER,
        check_out_at INTEGER,
        break_minutes INTEGER NOT NULL DEFAULT 0 CHECK (break_minutes >= 0),
        site_id TEXT,
        season_id TEXT,
        note TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER,
        UNIQUE(workspace_id, party_id, work_date)
      )
    ''');
    await customStatement('''
      INSERT INTO attendance_entries_v7 (
        id, workspace_id, party_id, work_date, status, wage_type, work_group_id,
        quantity, unit, rate_minor, amount_minor, check_in_at, check_out_at,
        break_minutes, site_id, season_id, note, created_at, updated_at, deleted_at
      )
      SELECT id, workspace_id, party_id, work_date, status, wage_type, work_group_id,
        quantity, unit, rate_minor, amount_minor, check_in_at, check_out_at,
        break_minutes, site_id, season_id, note, created_at, updated_at, deleted_at
      FROM attendance_entries
    ''');
    await customStatement('DROP TABLE attendance_entries');
    await customStatement('ALTER TABLE attendance_entries_v7 RENAME TO attendance_entries');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_workspace_date ON attendance_entries(workspace_id, work_date DESC, deleted_at)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_party_date ON attendance_entries(party_id, work_date DESC)');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_attendance_group ON attendance_entries(work_group_id)');
  }

}

Future<void> _migrateV1toV2(Migrator m) async {
  final database = m.database as AppDatabase;
  final accountsTable = database.accounts;
  await m.addColumn(accountsTable, accountsTable.accountType);
  await m.addColumn(accountsTable, accountsTable.isDefaultOrganization);
  await m.database.customStatement(
    "UPDATE accounts SET account_type = 'individual' WHERE account_type IS NULL",
  );
  await m.database.customStatement(
    "UPDATE accounts SET is_default_organization = 0 WHERE is_default_organization IS NULL",
  );
  await m.database.customStatement(
    "CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_mobile_number_unique ON accounts(mobile_number)",
  );
  await m.database.customStatement(
    "CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_is_default_org_unique ON accounts(id) WHERE is_default_organization = 1",
  );
}

Future<void> _migrateV2toV3(Migrator m) async {
  await m.database.customStatement('''
    CREATE TABLE IF NOT EXISTS financial_records (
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
    CREATE TABLE IF NOT EXISTS record_payments (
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
    'CREATE INDEX IF NOT EXISTS idx_financial_records_workspace_date ON financial_records(workspace_id, transaction_date DESC, deleted_at)',
  );
  await m.database.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_financial_records_workspace_type_date ON financial_records(workspace_id, record_type, transaction_date DESC, deleted_at)',
  );
  await m.database.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_financial_records_party ON financial_records(party_id)',
  );
  await m.database.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_record_payments_record_date ON record_payments(record_id, payment_date)',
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
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  });
}

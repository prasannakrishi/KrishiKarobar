import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../database/app_database.dart';
import '../domain/expense_category.dart';

class ExpenseCategoriesRepository {
  ExpenseCategoriesRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  static const _seedNames = <String>[
    'Seeds', 'Seedlings', 'Fertilizer', 'Organic Manure', 'Pesticides',
    'Herbicides', 'Fungicides', 'Plant Growth Regulators',
    'Land Preparation', 'Ploughing', 'Tractor Rental', 'Land Rent',
    'Sowing/Planting', 'Weeding', 'Pruning', 'Crop Maintenance', 'Harvesting',
    'Daily Wages', 'Staff Salary', 'Planting Labour', 'Harvesting Labour',
    'Irrigation', 'Water', 'Electricity', 'Fuel',
    'Tools', 'Equipment Purchase', 'Machinery Rental', 'Repair & Maintenance',
    'Transportation', 'Loading & Unloading', 'Packaging', 'Storage',
    'Animal Purchase', 'Animal Feed', 'Veterinary Services', 'Animal Medicines',
    'Dairy Supplies', 'Poultry Feed', 'Poultry Medicines',
    'Fish Feed', 'Fishery Medicines', 'Pond Maintenance',
    'Farm Construction', 'Fencing', 'Shed Maintenance',
    'Office Expenses', 'Communication', 'Internet', 'Marketing', 'Insurance',
    'Bank Charges', 'Taxes & Fees', 'Miscellaneous Expenses',
  ];

  Future<String> _workspaceId() async {
    return _db.transaction(() async {
      final existing = await _db.customSelect(
        'SELECT id FROM workspaces ORDER BY created_at ASC LIMIT 1',
      ).get();
      if (existing.isNotEmpty) return existing.first.read<String>('id');

      final account = await (_db.select(_db.accounts)
            ..where((t) => t.isDefaultOrganization.equals(true))
            ..limit(1))
          .getSingleOrNull() ??
          await (_db.select(_db.accounts)..limit(1)).getSingleOrNull();
      if (account == null) {
        throw StateError('No local account is available. Sign in before managing expense categories.');
      }

      final id = _uuid.v4();
      final now = DateTime.now();
      await _db.into(_db.workspaces).insert(WorkspacesCompanion(
        id: Value(id),
        name: Value(account.accountName),
        localOwnerId: Value(account.id),
        activityCategories: const Value(0),
        createdAt: Value(now),
        updatedAt: Value(now),
      ));
      return id;
    });
  }

  Future<void> _seed(String workspaceId) async {
    final marker = 'expense_categories_seed_v1_$workspaceId';
    final seeded = await _db.customSelect(
      'SELECT meta_value FROM app_meta WHERE meta_key = ?',
      variables: [Variable<String>(marker)],
    ).get();
    if (seeded.isNotEmpty) return;

    await _db.transaction(() async {
      for (final name in _seedNames) {
        final normalized = name.trim().toLowerCase();
        await _db.customStatement(
          '''INSERT OR IGNORE INTO expense_categories
          (id, workspace_id, name, normalized_name, is_preloaded, is_archived,
           created_at, updated_at, sync_status, version)
          VALUES (?, ?, ?, ?, 1, 0, ?, ?, 'Pending', 1)''',
          [_uuid.v4(), workspaceId, name, normalized,
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
            DateTime.now().millisecondsSinceEpoch ~/ 1000],
        );
      }
      await _db.customStatement(
        'INSERT OR REPLACE INTO app_meta (meta_key, meta_value) VALUES (?, ?)',
        [marker, '1'],
      );
    });
  }

  Future<List<ExpenseCategory>> getCategories({String search = ''}) async {
    final workspaceId = await _workspaceId();
    await _seed(workspaceId);
    final query = search.trim();
    final rows = await _db.customSelect(
      '''SELECT * FROM expense_categories
      WHERE workspace_id = ? AND is_archived = 0
      AND (? = '' OR name LIKE ? COLLATE NOCASE OR COALESCE(description, '') LIKE ? COLLATE NOCASE)
      ORDER BY is_preloaded DESC, name COLLATE NOCASE ASC''',
      variables: [
        Variable<String>(workspaceId),
        Variable<String>(query),
        Variable<String>('%$query%'),
        Variable<String>('%$query%'),
      ],
    ).get();
    return rows.map((row) => ExpenseCategory.fromMap(row.data)).toList(growable: false);
  }

  Future<bool> nameExists(String name, {String? exceptId}) async {
    final workspaceId = await _workspaceId();
    final rows = await _db.customSelect(
      '''SELECT id FROM expense_categories
      WHERE workspace_id = ? AND normalized_name = ? AND is_archived = 0
      AND (? IS NULL OR id != ?) LIMIT 1''',
      variables: [
        Variable<String>(workspaceId),
        Variable<String>(name.trim().toLowerCase()),
        Variable<String?>(exceptId),
        Variable<String?>(exceptId),
      ],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> save({
    String? id,
    required String name,
    String? description,
    String? iconIdentifier,
    String? imagePath,
  }) async {
    final workspaceId = await _workspaceId();
    if (await nameExists(name, exceptId: id)) {
      throw StateError('A category with this name already exists.');
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (id == null) {
      await _db.customStatement(
        '''INSERT INTO expense_categories
        (id, workspace_id, name, normalized_name, description, icon_identifier,
         image_path, is_preloaded, is_archived, created_at, updated_at, sync_status, version)
        VALUES (?, ?, ?, ?, ?, ?, ?, 0, 0, ?, ?, 'Pending', 1)''',
        [_uuid.v4(), workspaceId, name.trim(), name.trim().toLowerCase(),
          description?.trim().isEmpty == true ? null : description?.trim(),
          iconIdentifier, imagePath, now, now],
      );
    } else {
      await _db.customStatement(
        '''UPDATE expense_categories SET name = ?, normalized_name = ?, description = ?,
        icon_identifier = ?, image_path = ?, updated_at = ?, sync_status = 'Pending',
        version = version + 1 WHERE id = ? AND workspace_id = ? AND is_archived = 0''',
        [name.trim(), name.trim().toLowerCase(),
          description?.trim().isEmpty == true ? null : description?.trim(),
          iconIdentifier, imagePath, now, id, workspaceId],
      );
    }
  }

  Future<void> archive(String id) async {
    final workspaceId = await _workspaceId();
    await _db.customStatement(
      '''UPDATE expense_categories SET is_archived = 1, updated_at = ?,
      sync_status = 'Pending', version = version + 1
      WHERE id = ? AND workspace_id = ? AND is_archived = 0''',
      [DateTime.now().millisecondsSinceEpoch ~/ 1000, id, workspaceId],
    );
  }
}

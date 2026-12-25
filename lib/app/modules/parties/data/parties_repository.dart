import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../domain/party.dart';

class PartiesRepository {
  PartiesRepository(this.db);
  final AppDatabase db;
  static const _uuid = Uuid();
  static const availableRoles = ['Customer', 'Supplier', 'Employee', 'Worker', 'Other'];

  Future<String> _workspaceId() async {
    final rows = await db.customSelect('SELECT id FROM workspaces ORDER BY created_at LIMIT 1').get();
    if (rows.isNotEmpty) return rows.first.read<String>('id');
    final account = await (db.select(db.accounts)..limit(1)).getSingleOrNull();
    if (account == null) throw StateError('No local account found. Sign in before adding a party.');
    final id = _uuid.v4();
    final now = DateTime.now();
    await db.into(db.workspaces).insert(WorkspacesCompanion.insert(
      id: Value(id), name: account.accountName, localOwnerId: account.id,
      activityCategories: 0, createdAt: Value(now), updatedAt: Value(now),
    ));
    return id;
  }

  Future<List<Party>> getParties({bool includeArchived = false}) async {
    final workspaceId = await _workspaceId();
    final rows = await db.customSelect(
      'SELECT * FROM parties WHERE workspace_id = ? AND (? = 1 OR is_archived = 0) ORDER BY name COLLATE NOCASE',
      variables: [Variable<String>(workspaceId), Variable<int>(includeArchived ? 1 : 0)],
    ).get();
    final result = <Party>[];
    for (final row in rows) {
      final roles = await db.customSelect(
        'SELECT role FROM party_roles WHERE party_id = ? ORDER BY role',
        variables: [Variable<String>(row.read<String>('id'))],
      ).get();
      result.add(Party(
        id: row.read<String>('id'), name: row.read<String>('name'),
        phone: row.readNullable<String>('phone'), email: row.readNullable<String>('email'),
        address: row.readNullable<String>('address'), notes: row.readNullable<String>('notes'),
        roles: roles.map((r) => r.read<String>('role')).toList(),
        isArchived: row.read<int>('is_archived') == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at') * 1000),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at') * 1000),
      ));
    }
    return result;
  }

  Future<void> save(PartyDraft draft, {String? id}) async {
    if (draft.roles.isEmpty) throw ArgumentError('Select at least one party role.');
    if (draft.roles.any((role) => !availableRoles.contains(role))) throw ArgumentError('Invalid party role.');
    final workspaceId = await _workspaceId();
    final partyId = id ?? _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await db.transaction(() async {
      if (id == null) {
        await db.customStatement(
          'INSERT INTO parties (id, workspace_id, name, phone, email, address, notes, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [partyId, workspaceId, draft.name.trim(), _clean(draft.phone), _clean(draft.email), _clean(draft.address), _clean(draft.notes), now, now],
        );
      } else {
        await db.customStatement(
          'UPDATE parties SET name = ?, phone = ?, email = ?, address = ?, notes = ?, updated_at = ?, sync_status = \'Pending\', version = version + 1 WHERE id = ? AND workspace_id = ?',
          [draft.name.trim(), _clean(draft.phone), _clean(draft.email), _clean(draft.address), _clean(draft.notes), now, partyId, workspaceId],
        );
      }
      await db.customStatement('DELETE FROM party_roles WHERE party_id = ?', [partyId]);
      for (final role in draft.roles.toSet()) {
        await db.customStatement('INSERT INTO party_roles (party_id, role) VALUES (?, ?)', [partyId, role]);
      }
    });
  }

  String? _clean(String? value) => value == null || value.trim().isEmpty ? null : value.trim();

  Future<void> setArchived(String id, bool archived) async {
    await db.customStatement(
      "UPDATE parties SET is_archived = ?, updated_at = ?, sync_status = 'Pending', version = version + 1 WHERE id = ?",
      [archived ? 1 : 0, DateTime.now().millisecondsSinceEpoch ~/ 1000, id],
    );
  }
}

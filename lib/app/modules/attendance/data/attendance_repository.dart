import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:krishikarobar/database/app_database.dart';

class AttendanceWorker {
  const AttendanceWorker({required this.id, required this.name, required this.phone, required this.wageType, required this.defaultRateMinor, required this.status, required this.note});
  final String id, name, wageType;
  final String? phone, note;
  final int? defaultRateMinor;
  final String? status;
}

class AttendanceRepository {
  AttendanceRepository(this.db);
  final AppDatabase db;
  static const _uuid = Uuid();

  Future<String> _workspaceId() async {
    final rows = await db.customSelect('SELECT id FROM workspaces ORDER BY created_at LIMIT 1').get();
    if (rows.isEmpty) throw StateError('Workspace not found. Complete workspace setup first.');
    return rows.first.read<String>('id');
  }

  Future<List<AttendanceWorker>> getWorkers(DateTime date) async {
    final workspaceId = await _workspaceId();
    final day = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/ 1000;
    final rows = await db.customSelect('''
      SELECT p.id, p.name, p.phone,
             COALESCE(ws.wage_type, 'daily_wage') AS wage_type,
             ws.default_rate_minor,
             ae.status, ae.note
      FROM parties p
      INNER JOIN party_roles pr ON pr.party_id = p.id AND pr.role = 'Worker'
      LEFT JOIN worker_settings ws ON ws.party_id = p.id
      LEFT JOIN attendance_entries ae ON ae.party_id = p.id AND ae.workspace_id = p.workspace_id
        AND ae.work_date = ? AND ae.deleted_at IS NULL
      WHERE p.workspace_id = ? AND p.is_archived = 0
      ORDER BY p.name COLLATE NOCASE
    ''', variables: [Variable<int>(day), Variable<String>(workspaceId)]).get();
    return rows.map((r) => AttendanceWorker(
      id: r.read<String>('id'), name: r.read<String>('name'),
      phone: r.readNullable<String>('phone'), wageType: r.read<String>('wage_type'),
      defaultRateMinor: r.readNullable<int>('default_rate_minor'),
      status: r.readNullable<String>('status'), note: r.readNullable<String>('note'),
    )).toList();
  }

  Future<void> saveAttendance({
    required List<String> partyIds,
    required DateTime date,
    required String status,
    String? note,
  }) async {
    if (partyIds.isEmpty) throw ArgumentError('Select at least one worker.');
    if (!['present', 'half_day', 'absent'].contains(status)) throw ArgumentError('Invalid attendance type.');
    final workspaceId = await _workspaceId();
    final day = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/ 1000;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await db.transaction(() async {
      for (final partyId in partyIds) {
        final settings = await db.customSelect(
          'SELECT wage_type FROM worker_settings WHERE party_id = ?',
          variables: [Variable<String>(partyId)],
        ).getSingleOrNull();
        final wageType = settings?.read<String>('wage_type') ?? 'daily_wage';
        await db.customStatement('''
          INSERT INTO attendance_entries
            (id, workspace_id, party_id, work_date, status, wage_type, amount_minor, note, created_at, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, 0, ?, ?, ?)
          ON CONFLICT(workspace_id, party_id, work_date) DO UPDATE SET
            status = excluded.status, note = excluded.note, updated_at = excluded.updated_at,
            deleted_at = NULL
        ''', [_uuid.v4(), workspaceId, partyId, day, status, wageType, note?.trim().isEmpty == true ? null : note?.trim(), now, now]);
      }
    });
  }

  Future<void> addExistingPartyAsWorker(String partyId) async {
    await db.transaction(() async {
      await db.customStatement("INSERT OR IGNORE INTO party_roles (party_id, role) VALUES (?, 'Worker')", [partyId]);
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await db.customStatement('''
        INSERT OR IGNORE INTO worker_settings (party_id, wage_type, created_at, updated_at)
        VALUES (?, 'daily_wage', ?, ?)
      ''', [partyId, now, now]);
    });
  }

  Future<List<Map<String, String>>> getNonWorkers() async {
    final workspaceId = await _workspaceId();
    final rows = await db.customSelect('''
      SELECT p.id, p.name, COALESCE(p.phone, '') AS phone
      FROM parties p
      WHERE p.workspace_id = ? AND p.is_archived = 0
        AND NOT EXISTS (SELECT 1 FROM party_roles r WHERE r.party_id = p.id AND r.role = 'Worker')
      ORDER BY p.name COLLATE NOCASE
    ''', variables: [Variable<String>(workspaceId)]).get();
    return rows.map((r) => {'id': r.read<String>('id'), 'name': r.read<String>('name'), 'phone': r.read<String>('phone')}).toList();
  }

  Future<void> createWorker({
    required String name,
    String? phone,
    required String wageType,
    int? defaultRateMinor,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Worker name is required.');
    if (!['daily_wage', 'enter_wage_each_day', 'attendance_only', 'quantity_rate'].contains(wageType)) {
      throw ArgumentError('Invalid wage type.');
    }
    final workspaceId = await _workspaceId();
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await db.transaction(() async {
      await db.customStatement(
        'INSERT INTO parties (id, workspace_id, name, phone, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
        [id, workspaceId, cleanName, phone?.trim().isEmpty == true ? null : phone?.trim(), now, now],
      );
      await db.customStatement(
        "INSERT INTO party_roles (party_id, role) VALUES (?, 'Worker')",
        [id],
      );
      await db.customStatement('''
        INSERT INTO worker_settings (party_id, wage_type, default_rate_minor, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?)
      ''', [id, wageType, defaultRateMinor, now, now]);
    });
  }

  Future<List<AttendanceHistoryItem>> getHistory({int days = 90}) async {
    final workspaceId = await _workspaceId();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: days - 1)).millisecondsSinceEpoch ~/ 1000;
    final rows = await db.customSelect('''
      SELECT ae.id, ae.party_id, p.name AS worker_name, ae.work_date,
             ae.status, ae.note, ae.amount_minor, ae.wage_type
      FROM attendance_entries ae
      INNER JOIN parties p ON p.id = ae.party_id
      WHERE ae.workspace_id = ? AND ae.work_date >= ? AND ae.deleted_at IS NULL
      ORDER BY ae.work_date DESC, p.name COLLATE NOCASE
    ''', variables: [Variable<String>(workspaceId), Variable<int>(start)]).get();
    return rows.map((r) => AttendanceHistoryItem(
      id: r.read<String>('id'),
      partyId: r.read<String>('party_id'),
      workerName: r.read<String>('worker_name'),
      workDate: DateTime.fromMillisecondsSinceEpoch(r.read<int>('work_date') * 1000),
      status: r.read<String>('status'),
      note: r.readNullable<String>('note'),
      amountMinor: r.read<int>('amount_minor'),
      wageType: r.read<String>('wage_type'),
    )).toList();
  }

}


class AttendanceHistoryItem {
  const AttendanceHistoryItem({
    required this.id, required this.partyId, required this.workerName,
    required this.workDate, required this.status, required this.note,
    required this.amountMinor, required this.wageType,
  });
  final String id, partyId, workerName, status, wageType;
  final DateTime workDate;
  final String? note;
  final int amountMinor;
}

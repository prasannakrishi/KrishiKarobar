import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/financial_record.dart';
import '../../domain/entities/record_payment.dart';
import '../../domain/repositories/records_repository.dart';
import '../../../database/app_database.dart';

class DriftRecordsRepository implements RecordsRepository {
  DriftRecordsRepository(this._database, this._workspaceId);

  final AppDatabase _database;
  final String _workspaceId;
  final Uuid _uuid = const Uuid();

  @override
  Future<List<RecordWithSettlement>> getRecords(RecordsQuery query) async {
    final where = <String>[
      'r.workspace_id = ?',
      'r.deleted_at IS NULL',
    ];
    final variables = <Variable<Object>>[Variable.withString(_workspaceId)];

    if (query.type != null) {
      where.add('r.record_type = ?');
      variables.add(Variable.withString(query.type!.name));
    }
    if (query.fromDate != null) {
      where.add('r.transaction_date >= ?');
      variables.add(Variable.withInt(_toUnixSeconds(query.fromDate!)));
    }
    if (query.toDate != null) {
      where.add('r.transaction_date < ?');
      variables.add(Variable.withInt(
        _toUnixSeconds(query.toDate!.add(const Duration(days: 1))),
      ));
    }
    final search = query.searchQuery?.trim();
    if (search != null && search.isNotEmpty) {
      where.add('(LOWER(r.title) LIKE ? OR LOWER(r.category_id) LIKE ?)');
      final pattern = '%${search.toLowerCase()}%';
      variables
        ..add(Variable.withString(pattern))
        ..add(Variable.withString(pattern));
    }

    final status = query.paymentStatus;
    final having = status == null
        ? ''
        : switch (status) {
            RecordPaymentStatus.unpaid => 'HAVING paid_minor = 0',
            RecordPaymentStatus.partial =>
              'HAVING paid_minor > 0 AND paid_minor < r.amount_minor',
            RecordPaymentStatus.paid => 'HAVING paid_minor >= r.amount_minor',
          };

    final rows = await _database.customSelect(
      '''
      SELECT r.*,
        COALESCE(SUM(p.amount_minor), 0) AS paid_minor
      FROM financial_records r
      LEFT JOIN record_payments p ON p.record_id = r.id
      WHERE ${where.join(' AND ')}
      GROUP BY r.id
      ${having.isEmpty ? '' : having}
      ORDER BY r.transaction_date DESC, r.created_at DESC
      ''',
      variables: variables,
    ).get();

    return rows.map((row) {
      final record = _mapRecord(row.data);
      final paid = row.read<int>('paid_minor');
      return RecordWithSettlement(
        record: record,
        settlement: RecordSettlement(
          recordAmountMinor: record.amountMinor,
          paidAmountMinor: paid,
        ),
      );
    }).toList(growable: false);
  }

  @override
  Future<RecordsSummary> getSummary({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final where = <String>[
      'workspace_id = ?',
      'deleted_at IS NULL',
    ];
    final variables = <Variable<Object>>[Variable.withString(_workspaceId)];
    if (fromDate != null) {
      where.add('transaction_date >= ?');
      variables.add(Variable.withInt(_toUnixSeconds(fromDate)));
    }
    if (toDate != null) {
      where.add('transaction_date < ?');
      variables.add(Variable.withInt(
        _toUnixSeconds(toDate.add(const Duration(days: 1))),
      ));
    }
    final row = await _database.customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN record_type = 'income' THEN amount_minor ELSE 0 END), 0) AS income_minor,
        COALESCE(SUM(CASE WHEN record_type = 'expense' THEN amount_minor ELSE 0 END), 0) AS expense_minor,
        COUNT(*) AS record_count
      FROM financial_records
      WHERE ${where.join(' AND ')}
      ''',
      variables: variables,
    ).getSingle();

    return RecordsSummary(
      incomeMinor: row.read<int>('income_minor'),
      expenseMinor: row.read<int>('expense_minor'),
      recordCount: row.read<int>('record_count'),
    );
  }

  @override
  Future<void> saveRecord(FinancialRecord record) async {
    if (record.workspaceId != _workspaceId) {
      throw ArgumentError('Record workspace does not match repository scope.');
    }
    await _database.customStatement(
      '''
      INSERT INTO financial_records (
        id, workspace_id, record_type, title, category_id, amount_minor,
        transaction_date, party_id, site_id, season_id, quantity, unit,
        rate_minor, note, due_date, created_at, updated_at, deleted_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        record_type = excluded.record_type,
        title = excluded.title,
        category_id = excluded.category_id,
        amount_minor = excluded.amount_minor,
        transaction_date = excluded.transaction_date,
        party_id = excluded.party_id,
        site_id = excluded.site_id,
        season_id = excluded.season_id,
        quantity = excluded.quantity,
        unit = excluded.unit,
        rate_minor = excluded.rate_minor,
        note = excluded.note,
        due_date = excluded.due_date,
        updated_at = excluded.updated_at,
        deleted_at = excluded.deleted_at
      ''',
      [
        record.id, record.workspaceId, record.type.name, record.title,
        record.categoryId, record.amountMinor,
        _toUnixSeconds(record.transactionDate), record.partyId, record.siteId,
        record.seasonId, record.quantity, record.unit, record.rateMinor,
        record.note, record.dueDate == null ? null : _toUnixSeconds(record.dueDate!),
        _toUnixSeconds(record.createdAt), _toUnixSeconds(record.updatedAt),
        record.deletedAt == null ? null : _toUnixSeconds(record.deletedAt!),
      ],
    );
  }

  @override
  Future<void> addPayment(RecordPayment payment) async {
    await _database.transaction(() async {
      final row = await _database.customSelect(
        '''
        SELECT r.amount_minor,
          COALESCE((SELECT SUM(p.amount_minor) FROM record_payments p
                    WHERE p.record_id = r.id), 0) AS paid_minor
        FROM financial_records r
        WHERE r.id = ? AND r.workspace_id = ? AND r.deleted_at IS NULL
        ''',
        variables: [
          Variable.withString(payment.recordId),
          Variable.withString(_workspaceId),
        ],
      ).getSingleOrNull();

      if (row == null) {
        throw StateError('Record not found in the active workspace.');
      }
      final amount = row.read<int>('amount_minor');
      final paid = row.read<int>('paid_minor');
      if (payment.amountMinor > amount - paid) {
        throw ArgumentError('Payment exceeds the outstanding balance.');
      }

      await _database.customStatement(
        '''
        INSERT INTO record_payments (
          id, record_id, amount_minor, payment_date, method,
          reference, note, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          payment.id, payment.recordId, payment.amountMinor,
          _toUnixSeconds(payment.paymentDate), payment.method,
          payment.reference, payment.note, _toUnixSeconds(payment.createdAt),
        ],
      );
    });
  }

  @override
  Future<void> deleteRecord(String recordId) async {
    await _database.customStatement(
      '''
      UPDATE financial_records
      SET deleted_at = ?, updated_at = ?
      WHERE id = ? AND workspace_id = ? AND deleted_at IS NULL
      ''',
      [
        _toUnixSeconds(DateTime.now()),
        _toUnixSeconds(DateTime.now()),
        recordId,
        _workspaceId,
      ],
    );
  }

  FinancialRecord _mapRecord(Map<String, dynamic> data) {
    DateTime date(String key) =>
        DateTime.fromMillisecondsSinceEpoch((data[key] as int) * 1000);
    DateTime? nullableDate(String key) {
      final value = data[key] as int?;
      return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }

    return FinancialRecord(
      id: data['id'] as String,
      workspaceId: data['workspace_id'] as String,
      type: FinancialRecordType.values.byName(data['record_type'] as String),
      title: data['title'] as String,
      categoryId: data['category_id'] as String,
      amountMinor: data['amount_minor'] as int,
      transactionDate: date('transaction_date'),
      partyId: data['party_id'] as String?,
      siteId: data['site_id'] as String?,
      seasonId: data['season_id'] as String?,
      quantity: data['quantity'] as double?,
      unit: data['unit'] as String?,
      rateMinor: data['rate_minor'] as int?,
      note: data['note'] as String?,
      dueDate: nullableDate('due_date'),
      createdAt: date('created_at'),
      updatedAt: date('updated_at'),
      deletedAt: nullableDate('deleted_at'),
    );
  }

  int _toUnixSeconds(DateTime date) =>
      date.toUtc().millisecondsSinceEpoch ~/ 1000;

}

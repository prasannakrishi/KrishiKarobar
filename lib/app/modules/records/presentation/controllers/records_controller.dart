import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../../data/repositories/drift_records_repository.dart';
import '../../domain/entities/financial_record.dart';
import '../../domain/entities/record_payment.dart';
import '../../domain/repositories/records_repository.dart';

class RecordsController extends GetxController {
  RecordsController(this.db);
  final AppDatabase db;
  final rows = <RecordWithSettlement>[].obs;
  final summary = const RecordsSummary(incomeMinor: 0, expenseMinor: 0, recordCount: 0).obs;
  final tab = 0.obs;
  final loading = false.obs;
  final status = Rxn<RecordPaymentStatus>();
  final fromDate = Rxn<DateTime>();
  final toDate = Rxn<DateTime>();
  final search = TextEditingController();
  RecordsRepository? repository;
  String? workspaceId;
  final uuid = const Uuid();

  @override
  void onInit() { super.onInit(); refreshRecords(); }

  @override
  void onClose() { search.dispose(); super.onClose(); }

  Future<void> refreshRecords() async {
    loading.value = true;
    try {
      final workspaces = await db.select(db.workspaces).get();
      if (workspaces.isEmpty) { rows.clear(); return; }
      workspaceId = workspaces.first.id;
      repository ??= DriftRecordsRepository(db, workspaceId!);
      final type = tab.value == 1 ? FinancialRecordType.income
          : tab.value == 2 ? FinancialRecordType.expense : null;
      rows.assignAll(await repository!.getRecords(RecordsQuery(
        type: type, paymentStatus: status.value, searchQuery: search.text,
        fromDate: fromDate.value, toDate: toDate.value,
      )));
      summary.value = await repository!.getSummary(fromDate: _fiscalYearStart(), toDate: DateTime.now());
    } catch (_) {
      Get.snackbar('Records', 'Could not load records. Please retry.');
    } finally { loading.value = false; }
  }

  Future<void> selectTab(int value) async { tab.value = value; await refreshRecords(); }

  Future<void> save({
    required FinancialRecordType type,
    required String title,
    required String category,
    required int amountMinor,
    required DateTime date,
    String? partyId,
    DateTime? dueDate,
    String? note,
  }) async {
    final workspace = workspaceId;
    final repo = repository;
    if (workspace == null || repo == null) throw StateError('Workspace unavailable');
    final now = DateTime.now();
    await repo.saveRecord(FinancialRecord(
      id: uuid.v4(), workspaceId: workspace, type: type, title: title,
      categoryId: category, amountMinor: amountMinor, transactionDate: date,
      createdAt: now, updatedAt: now, partyId: partyId, dueDate: dueDate, note: note,
    ));
    await refreshRecords();
  }

  Future<void> addPayment(RecordWithSettlement row, int amountMinor) async {
    if (amountMinor <= 0 || amountMinor > row.settlement.outstandingMinor) {
      throw ArgumentError('Payment must not exceed the outstanding balance.');
    }
    await repository!.addPayment(RecordPayment(
      id: uuid.v4(), recordId: row.record.id, amountMinor: amountMinor,
      paymentDate: DateTime.now(), createdAt: DateTime.now(),
    ));
    await refreshRecords();
  }

  Future<void> setDateRange(DateTime? start, DateTime? end) async {
    fromDate.value = start;
    toDate.value = end;
    await refreshRecords();
  }

  Future<void> showDateFilter() async {
    final picked = await showDateRangePicker(
      context: Get.context!, firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDateRange: fromDate.value == null ? null : DateTimeRange(
        start: fromDate.value!, end: toDate.value ?? fromDate.value!),
    );
    if (picked != null) await setDateRange(picked.start, picked.end);
  }

  void clearFilters() {
    status.value = null;
    fromDate.value = null;
    toDate.value = null;
    refreshRecords();
  }

  DateTime _fiscalYearStart() {
    final now = DateTime.now();
    final beforeNepalFiscalStart = now.month < 7 || (now.month == 7 && now.day < 16);
    return DateTime(beforeNepalFiscalStart ? now.year - 1 : now.year, 7, 16);
  }

  Future<void> chooseStatus(RecordPaymentStatus? value) async {
    status.value = value;
    await refreshRecords();
  }
}

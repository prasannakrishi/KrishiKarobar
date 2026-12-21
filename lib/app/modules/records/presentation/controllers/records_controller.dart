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
      )));
      summary.value = await repository!.getSummary();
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

  Future<void> chooseStatus(RecordPaymentStatus? value) async {
    status.value = value;
    await refreshRecords();
  }
}

import '../entities/financial_record.dart';
import '../entities/record_payment.dart';

class RecordsQuery {
  const RecordsQuery({
    this.type,
    this.fromDate,
    this.toDate,
    this.paymentStatus,
    this.searchQuery,
  });

  final FinancialRecordType? type;
  final DateTime? fromDate;
  final DateTime? toDate;
  final RecordPaymentStatus? paymentStatus;
  final String? searchQuery;
}

class RecordWithSettlement {
  const RecordWithSettlement({
    required this.record,
    required this.settlement,
  });

  final FinancialRecord record;
  final RecordSettlement settlement;
}

class RecordsSummary {
  const RecordsSummary({
    required this.incomeMinor,
    required this.expenseMinor,
    required this.recordCount,
  });

  final int incomeMinor;
  final int expenseMinor;
  final int recordCount;

  int get profitMinor => incomeMinor - expenseMinor;
}

abstract interface class RecordsRepository {
  Stream<List<RecordWithSettlement>> watchRecords(RecordsQuery query);
  Future<RecordsSummary> getSummary({
    DateTime? fromDate,
    DateTime? toDate,
  });
  Future<void> saveRecord(FinancialRecord record);
  Future<void> addPayment(RecordPayment payment);
  Future<void> deleteRecord(String recordId);
}

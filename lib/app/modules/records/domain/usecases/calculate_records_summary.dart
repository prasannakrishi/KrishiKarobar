import '../entities/financial_record.dart';
import '../repositories/records_repository.dart';

class CalculateRecordsSummary {
  const CalculateRecordsSummary();

  RecordsSummary call(Iterable<FinancialRecord> records) {
    var income = 0;
    var expense = 0;
    var count = 0;

    for (final record in records) {
      if (record.deletedAt != null) continue;
      count++;
      if (record.type == FinancialRecordType.income) {
        income += record.amountMinor;
      } else {
        expense += record.amountMinor;
      }
    }

    return RecordsSummary(
      incomeMinor: income,
      expenseMinor: expense,
      recordCount: count,
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:krishikarobar/app/modules/records/domain/entities/financial_record.dart';
import 'package:krishikarobar/app/modules/records/domain/entities/record_payment.dart';
import 'package:krishikarobar/app/modules/records/domain/usecases/calculate_record_settlement.dart';
import 'package:krishikarobar/app/modules/records/domain/usecases/calculate_records_summary.dart';

void main() {
  group('CalculateRecordSettlement', () {
    const useCase = CalculateRecordSettlement();

    test('returns unpaid when no payment exists', () {
      final result = useCase(recordAmountMinor: 10000, payments: const []);
      expect(result.paidAmountMinor, 0);
      expect(result.outstandingMinor, 10000);
      expect(result.status, RecordPaymentStatus.unpaid);
    });

    test('calculates partial settlement from linked payments', () {
      final result = useCase(
        recordAmountMinor: 10000,
        payments: [
          RecordPayment(id: 'p1', recordId: 'r1', amountMinor: 2500,
            paymentDate: DateTime(2026, 12, 1), createdAt: DateTime(2026, 12, 1)),
          RecordPayment(id: 'p2', recordId: 'r1', amountMinor: 1500,
            paymentDate: DateTime(2026, 12, 2), createdAt: DateTime(2026, 12, 2)),
        ],
      );
      expect(result.paidAmountMinor, 4000);
      expect(result.outstandingMinor, 6000);
      expect(result.status, RecordPaymentStatus.partial);
    });

    test('marks fully settled record as paid', () {
      final result = useCase(recordAmountMinor: 5000, payments: [
        RecordPayment(id: 'p1', recordId: 'r1', amountMinor: 5000,
          paymentDate: DateTime(2026, 12, 1), createdAt: DateTime(2026, 12, 1)),
      ]);
      expect(result.outstandingMinor, 0);
      expect(result.status, RecordPaymentStatus.paid);
    });
  });

  group('CalculateRecordsSummary', () {
    const useCase = CalculateRecordsSummary();
    final date = DateTime(2026, 12, 21);

    FinancialRecord record(String id, FinancialRecordType type, int amount,
        {DateTime? deletedAt}) => FinancialRecord(
      id: id, workspaceId: 'w1', type: type, title: id, categoryId: 'general',
      amountMinor: amount, transactionDate: date, createdAt: date,
      updatedAt: date, deletedAt: deletedAt,
    );

    test('calculates income, expense, profit and count in minor units', () {
      final result = useCase([
        record('i1', FinancialRecordType.income, 15000),
        record('e1', FinancialRecordType.expense, 4500),
      ]);
      expect(result.incomeMinor, 15000);
      expect(result.expenseMinor, 4500);
      expect(result.profitMinor, 10500);
      expect(result.recordCount, 2);
    });

    test('excludes soft-deleted records', () {
      final result = useCase([
        record('i1', FinancialRecordType.income, 10000),
        record('i2', FinancialRecordType.income, 5000, deletedAt: date),
      ]);
      expect(result.incomeMinor, 10000);
      expect(result.recordCount, 1);
    });
  });
}

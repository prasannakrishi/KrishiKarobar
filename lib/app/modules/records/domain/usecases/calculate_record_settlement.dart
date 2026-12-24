import '../entities/record_payment.dart';

class CalculateRecordSettlement {
  const CalculateRecordSettlement();

  RecordSettlement call({
    required int recordAmountMinor,
    required Iterable<RecordPayment> payments,
  }) {
    final paid = payments.fold<int>(
      0,
      (total, payment) => total + payment.amountMinor,
    );
    return RecordSettlement(
      recordAmountMinor: recordAmountMinor,
      paidAmountMinor: paid,
    );
  }
}

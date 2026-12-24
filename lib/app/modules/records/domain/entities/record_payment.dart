class RecordPayment {
  const RecordPayment({
    required this.id,
    required this.recordId,
    required this.amountMinor,
    required this.paymentDate,
    required this.createdAt,
    this.method,
    this.reference,
    this.note,
  }) : assert(amountMinor > 0);

  final String id;
  final String recordId;
  final int amountMinor;
  final DateTime paymentDate;
  final DateTime createdAt;
  final String? method;
  final String? reference;
  final String? note;
}

class RecordSettlement {
  const RecordSettlement({
    required this.recordAmountMinor,
    required this.paidAmountMinor,
  }) : assert(recordAmountMinor >= 0), assert(paidAmountMinor >= 0);

  final int recordAmountMinor;
  final int paidAmountMinor;

  int get outstandingMinor =>
      (recordAmountMinor - paidAmountMinor).clamp(0, recordAmountMinor).toInt();

  RecordPaymentStatus get status {
    if (paidAmountMinor <= 0) return RecordPaymentStatus.unpaid;
    if (paidAmountMinor >= recordAmountMinor) return RecordPaymentStatus.paid;
    return RecordPaymentStatus.partial;
  }
}

enum RecordPaymentStatus { unpaid, partial, paid }

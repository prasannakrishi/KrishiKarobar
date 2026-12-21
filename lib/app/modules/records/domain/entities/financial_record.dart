enum FinancialRecordType { income, expense }

enum RecordPaymentStatus { unpaid, partial, paid }

class FinancialRecord {
  const FinancialRecord({
    required this.id,
    required this.workspaceId,
    required this.type,
    required this.title,
    required this.categoryId,
    required this.amountMinor,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
    this.partyId,
    this.siteId,
    this.seasonId,
    this.quantity,
    this.unit,
    this.rateMinor,
    this.note,
    this.dueDate,
    this.deletedAt,
  }) : assert(amountMinor > 0);

  final String id;
  final String workspaceId;
  final FinancialRecordType type;
  final String title;
  final String categoryId;
  final int amountMinor;
  final DateTime transactionDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? partyId;
  final String? siteId;
  final String? seasonId;
  final double? quantity;
  final String? unit;
  final int? rateMinor;
  final String? note;
  final DateTime? dueDate;
  final DateTime? deletedAt;
}

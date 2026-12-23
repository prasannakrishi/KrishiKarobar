class Party {
  const Party({
    required this.id, required this.name, required this.phone,
    required this.email, required this.address, required this.notes,
    required this.roles, required this.isArchived,
    required this.createdAt, required this.updatedAt,
  });
  final String id, name;
  final String? phone, email, address, notes;
  final List<String> roles;
  final bool isArchived;
  final DateTime createdAt, updatedAt;
}

class PartyDraft {
  const PartyDraft({
    required this.name, this.phone, this.email, this.address,
    this.notes, required this.roles,
  });
  final String name;
  final String? phone, email, address, notes;
  final List<String> roles;
}

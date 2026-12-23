class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.workspaceId,
    required this.name,
    this.description,
    this.iconIdentifier,
    this.imagePath,
    required this.isPreloaded,
    required this.isArchived,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String? description;
  final String? iconIdentifier;
  final String? imagePath;
  final bool isPreloaded;
  final bool isArchived;

  factory ExpenseCategory.fromMap(Map<String, Object?> map) => ExpenseCategory(
    id: map['id']! as String,
    workspaceId: map['workspace_id']! as String,
    name: map['name']! as String,
    description: map['description'] as String?,
    iconIdentifier: map['icon_identifier'] as String?,
    imagePath: map['image_path'] as String?,
    isPreloaded: (map['is_preloaded']! as int) == 1,
    isArchived: (map['is_archived']! as int) == 1,
  );
}

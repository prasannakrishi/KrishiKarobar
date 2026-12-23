class CropCategory {
  const CropCategory({required this.id, required this.name, this.description});
  final String id;
  final String name;
  final String? description;

  factory CropCategory.fromMap(Map<String, dynamic> row) => CropCategory(
    id: row['id'] as String,
    name: row['name'] as String,
    description: row['description'] as String?,
  );
}

class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.iconEmoji,
    this.description,
    this.imagePath,
    this.isSystemSeed = false,
  });

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String iconEmoji;
  final String? description;
  final String? imagePath;
  final bool isSystemSeed;

  factory Crop.fromMap(Map<String, dynamic> row) => Crop(
    id: row['id'] as String,
    name: row['name'] as String,
    categoryId: row['category_id'] as String,
    categoryName: row['category_name'] as String,
    iconEmoji: row['icon_emoji'] as String? ?? '🌱',
    description: row['description'] as String?,
    imagePath: row['image_path'] as String?,
    isSystemSeed: (row['is_system_seed'] as int? ?? 0) == 1,
  );
}

class CropDraft {
  const CropDraft({
    required this.name,
    required this.categoryId,
    required this.iconEmoji,
    this.description,
    this.imagePath,
  });

  final String name;
  final String categoryId;
  final String iconEmoji;
  final String? description;
  final String? imagePath;
}

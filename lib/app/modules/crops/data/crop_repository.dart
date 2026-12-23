import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../database/app_database.dart';
import '../domain/crop.dart';

class CropRepository {
  CropRepository(this._database);
  final AppDatabase _database;
  static const _uuid = Uuid();

  Future<List<CropCategory>> getCategories() async {
    final rows = await _database.customSelect(
      'SELECT id, name, description FROM crop_categories WHERE is_archived = 0 ORDER BY name COLLATE NOCASE',
    ).get();
    return rows.map((row) => CropCategory.fromMap(row.data)).toList();
  }

  Future<List<Crop>> getCrops({bool includeArchived = false}) async {
    final rows = await _database.customSelect(
      '''
      SELECT c.id, c.name, c.category_id, c.description, c.icon_emoji,
             c.image_path, c.is_system_seed, cc.name AS category_name
      FROM crops c
      INNER JOIN crop_categories cc ON cc.id = c.category_id
      ${includeArchived ? '' : 'WHERE c.is_archived = 0'}
      ORDER BY cc.name COLLATE NOCASE, c.name COLLATE NOCASE
      ''',
    ).get();
    return rows.map((row) => Crop.fromMap(row.data)).toList();
  }

  Future<void> saveCrop(CropDraft draft, {String? cropId}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (cropId == null) {
      await _database.customStatement(
        'INSERT INTO crops (id, name, category_id, description, icon_emoji, image_path, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [_uuid.v4(), draft.name.trim(), draft.categoryId, draft.description, draft.iconEmoji, draft.imagePath, now, now],
      );
    } else {
      await _database.customStatement(
        'UPDATE crops SET name = ?, category_id = ?, description = ?, icon_emoji = ?, image_path = ?, updated_at = ? WHERE id = ?',
        [draft.name.trim(), draft.categoryId, draft.description, draft.iconEmoji, draft.imagePath, now, cropId],
      );
    }
  }

  Future<void> archiveCrop(String cropId) async {
    await _database.customStatement(
      'UPDATE crops SET is_archived = 1, updated_at = ? WHERE id = ?',
      [DateTime.now().millisecondsSinceEpoch, cropId],
    );
  }

  Future<void> createCategory(String name) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.customStatement(
      'INSERT INTO crop_categories (id, name, is_system_seed, created_at, updated_at) VALUES (?, ?, 0, ?, ?)',
      [_uuid.v4(), name.trim(), now, now],
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    await _database.customStatement(
      'DELETE FROM crop_categories WHERE id = ? AND is_system_seed = 0',
      [categoryId],
    );
  }
}

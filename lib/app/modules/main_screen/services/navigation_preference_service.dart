import 'package:krishikarobar/database/app_database.dart';

class NavigationPreferenceService {
  NavigationPreferenceService(this._database);
  static const _storageKey = 'main_navigation_slots';
  final AppDatabase _database;

  Future<List<String>?> readSlotIds() async {
    final row = await (_database.select(_database.appMeta)..where((t)=>t.metaKey.equals(_storageKey))).getSingleOrNull();
    if (row == null || row.metaValue.trim().isEmpty) return null;
    return row.metaValue.split(',');
  }

  Future<void> saveSlotIds(List<String> ids) async {
    await _database.into(_database.appMeta).insertOnConflictUpdate(
      AppMetaCompanion.insert(metaKey:_storageKey, metaValue:ids.join(',')),
    );
  }
}

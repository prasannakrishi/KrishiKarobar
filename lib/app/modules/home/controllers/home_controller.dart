import 'package:get/get.dart';
import 'package:drift/drift.dart' as drift;
import 'package:krishikarobar/database/app_database.dart';
import '../../main_screen/controllers/main_screen_controller.dart';

class HomeController extends GetxController {
  HomeController(this._database, this._mainController);

  final AppDatabase _database;
  final MainScreenController _mainController;

  static const _quickActionsKey = 'home_quick_actions';
  static const defaultQuickActions = <String>[
    'add_income', 'add_expense', 'attendance', 'records',
    'my_crops', 'sites', 'parties', 'reports',
  ];

  final farms = <Farm>[].obs;
  final farmAreas = <String, double>{}.obs;
  final selectedSiteId = ''.obs;
  final quickActions = <String>[].obs;
  final isLoading = true.obs;
  final loadError = false.obs;

  static const quickActionLabels = <String, String>{
    'add_income': 'Add Income',
    'add_expense': 'Add Expense',
    'attendance': 'Attendance',
    'records': 'Records',
    'my_crops': 'My Crops',
    'sites': 'Sites',
    'parties': 'Parties',
    'reports': 'Reports',
  };

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    loadError.value = false;
    try {
      final storedActions = await (_database.select(_database.appMeta)
            ..where((row) => row.metaKey.equals(_quickActionsKey)))
          .getSingleOrNull();
      if (storedActions != null) {
        final parsed = storedActions.metaValue.split(',')
            .where(quickActionLabels.containsKey).toSet().toList();
        quickActions.assignAll(parsed);
      } else {
        quickActions.assignAll(defaultQuickActions);
      }

      final rows = await (_database.select(_database.farms)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([(row) => drift.OrderingTerm.asc(row.name)]))
          .get();
      farms.assignAll(rows);

      final areas = <String, double>{};
      for (final farm in rows) {
        final landRows = await (_database.select(_database.lands)
              ..where((row) => row.farmId.equals(farm.id) & row.deletedAt.isNull()))
            .get();
        areas[farm.id] = landRows.fold<double>(
          0,
          (total, land) => total + land.areaSquareMeters,
        );
      }
      farmAreas.assignAll(areas);
      if (selectedSiteId.value.isNotEmpty &&
          !rows.any((farm) => farm.id == selectedSiteId.value)) {
        selectedSiteId.value = '';
      }
    } catch (_) {
      loadError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  List<Farm> get visibleFarms => selectedSiteId.value.isEmpty
      ? farms.toList(growable: false)
      : farms.where((farm) => farm.id == selectedSiteId.value).toList(growable: false);

  Future<bool> saveQuickActions(List<String> actions) async {
    final unique = actions.where(quickActionLabels.containsKey).toSet().toList();
    try {
      await _database.into(_database.appMeta).insertOnConflictUpdate(
        AppMetaCompanion.insert(
          metaKey: _quickActionsKey,
          metaValue: unique.join(','),
        ),
      );
      quickActions.assignAll(unique);
      return true;
    } catch (_) {
      Get.snackbar('Quick Actions', 'Could not save your shortcuts.');
      return false;
    }
  }

  void openQuickAction(String id) {
    final destination = switch (id) {
      'attendance' => 'attendance',
      'sites' => 'sites',
      'parties' => 'parties',
      'reports' => 'reports',
      'my_crops' => 'activities',
      'add_income' || 'add_expense' || 'records' => 'records',
      _ => 'home',
    };
    _mainController.openDrawerDestination(destination);
  }

  String areaLabel(String farmId) {
    final area = farmAreas[farmId] ?? 0;
    if (area <= 0) return 'Area not set';
    if (area >= 10000) return '${(area / 10000).toStringAsFixed(2)} ha';
    return '${area.toStringAsFixed(area == area.roundToDouble() ? 0 : 2)} m²';
  }
}

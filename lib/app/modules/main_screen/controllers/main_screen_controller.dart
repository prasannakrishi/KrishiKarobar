import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../constants/main_navigation_constants.dart';
import '../services/navigation_preference_service.dart';

class MainScreenController extends GetxController {
  MainScreenController(this._database);
  final AppDatabase _database;
  late final NavigationPreferenceService _preferences;
  final slotModuleIds = MainNavigationConstants.defaultSlotIds.toList().obs;
  final activePageId = 'home'.obs;
  final isLoading = true.obs;

  int get currentIndex {
    final index = slotModuleIds.indexOf(activePageId.value);
    return index < 0 ? 0 : index;
  }

  @override
  void onInit() {
    super.onInit();
    _preferences = NavigationPreferenceService(_database);
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      final saved = await _preferences.readSlotIds();
      if (saved != null && isValidSlotConfiguration(saved)) slotModuleIds.assignAll(saved);
    } catch (_) {
      // Use defaults when local preference data is unavailable.
    } finally {
      isLoading.value = false;
    }
  }

  void selectSlot(int index) {
    if (index >= 0 && index < slotModuleIds.length) activePageId.value = slotModuleIds[index];
  }

  void openDrawerDestination(String id) {
    activePageId.value = id;
    Get.back();
  }

  List<String> availableModulesForSlot(int slotIndex, List<String> draft) {
    if (slotIndex < 1 || slotIndex > 3 || draft.length != 5) return const [];
    final current = draft[slotIndex];
    final usedElsewhere = draft.asMap().entries
        .where((entry)=>entry.key != slotIndex).map((entry)=>entry.value).toSet();
    return MainNavigationConstants.configurableItems
        .where((item)=>item.id == current || !usedElsewhere.contains(item.id))
        .map((item)=>item.id).toList(growable:false);
  }

  Future<bool> saveSlotConfiguration(List<String> proposed) async {
    if (!isValidSlotConfiguration(proposed)) {
      Get.snackbar('navigation_error'.tr, 'navigation_duplicate_error'.tr);
      return false;
    }
    try {
      await _preferences.saveSlotIds(proposed);
      slotModuleIds.assignAll(proposed);
      if (!proposed.contains(activePageId.value)) activePageId.value = proposed.first;
      return true;
    } catch (_) {
      Get.snackbar('navigation_error'.tr, 'navigation_save_error'.tr);
      return false;
    }
  }

  bool isValidSlotConfiguration(List<String> ids) {
    if (ids.length != 5 || ids.first != 'home' || ids.last != 'more') return false;
    if (ids.toSet().length != ids.length) return false;
    return ids.skip(1).take(3).every((id)=>
      MainNavigationConstants.configurableItems.any((item)=>item.id==id));
  }

  void openNotifications() => Get.snackbar('notifications'.tr, 'notifications_placeholder'.tr);
  void openSettings() => Get.snackbar('settings'.tr, 'settings_placeholder'.tr);
}

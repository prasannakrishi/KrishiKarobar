import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';

import '../../sites/data/repositories/drift_sites_repository.dart';
import '../../sites/presentation/controllers/sites_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../expenses_categories/controllers/expense_categories_controller.dart';
import '../../expenses_categories/data/expense_categories_repository.dart';
import '../controllers/main_screen_controller.dart';

class MainScreenBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppDatabase>()) {
      Get.put<AppDatabase>(AppDatabase(), permanent: true);
    }
    if (!Get.isRegistered<SitesController>()) {
      Get.put<SitesController>(
        SitesController(DriftSitesRepository(Get.find<AppDatabase>())),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ExpenseCategoriesController>()) {
      Get.put<ExpenseCategoriesController>(
        ExpenseCategoriesController(
          ExpenseCategoriesRepository(Get.find<AppDatabase>()),
        ),
        permanent: true,
      );
    }
    Get.lazyPut<MainScreenController>(
      () => MainScreenController(Get.find<AppDatabase>()),
    );
    Get.lazyPut<HomeController>(
      () => HomeController(Get.find<AppDatabase>(), Get.find<MainScreenController>()),
    );
  }
}

import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';

import '../../home/controllers/home_controller.dart';
import '../../attendance/presentation/attendance_binding.dart';
import '../../records/presentation/bindings/records_binding.dart';
import '../../sites/data/repositories/drift_sites_repository.dart';
import '../../sites/presentation/controllers/sites_controller.dart';
import '../../parties/data/parties_repository.dart';
import '../../parties/presentation/parties_controller.dart';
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
    if (!Get.isRegistered<PartiesController>()) {
      Get.put<PartiesController>(
        PartiesController(PartiesRepository(Get.find<AppDatabase>())),
        permanent: true,
      );
    }
    Get.lazyPut<MainScreenController>(
      () => MainScreenController(Get.find<AppDatabase>()),
    );
    Get.lazyPut<HomeController>(
      () => HomeController(Get.find<AppDatabase>(), Get.find<MainScreenController>()),
    );
    RecordsBinding().dependencies();
    AttendanceBinding().dependencies();
  }
}

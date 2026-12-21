import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../controllers/main_screen_controller.dart';
import '../../home/controllers/home_controller.dart';

class MainScreenBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppDatabase>()) Get.put<AppDatabase>(AppDatabase(), permanent:true);
    Get.lazyPut<MainScreenController>(()=>MainScreenController(Get.find<AppDatabase>()));
    Get.lazyPut<HomeController>(()=>HomeController(Get.find<AppDatabase>(), Get.find<MainScreenController>()));
  }
}

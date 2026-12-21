import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../controllers/main_screen_controller.dart';
import '../../records/presentation/bindings/records_binding.dart';

class MainScreenBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AppDatabase>()) Get.put<AppDatabase>(AppDatabase(), permanent:true);
    Get.lazyPut<MainScreenController>(()=>MainScreenController(Get.find<AppDatabase>()));
    RecordsBinding().dependencies();
  }
}

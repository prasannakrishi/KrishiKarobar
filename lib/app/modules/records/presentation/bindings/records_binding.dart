import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../controllers/records_controller.dart';
class RecordsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RecordsController>()) Get.lazyPut(() => RecordsController(Get.find<AppDatabase>()));
  }
}

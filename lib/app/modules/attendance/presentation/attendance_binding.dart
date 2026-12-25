import 'package:get/get.dart';
import 'package:krishikarobar/database/app_database.dart';
import '../data/attendance_repository.dart';
import 'attendance_controller.dart';

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AttendanceController>()) {
      Get.put(AttendanceController(AttendanceRepository(Get.find<AppDatabase>())), permanent: true);
    }
  }
}

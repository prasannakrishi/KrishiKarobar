import 'package:get/get.dart';

import '../controllers/workspace_setup_controller.dart';

class WorkspaceSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WorkspaceSetupController());
  }
}

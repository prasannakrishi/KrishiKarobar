import 'package:get/get.dart';

import '../modules/welcome/bindings/welcome_binding.dart';
import '../modules/welcome/views/welcome_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/signup/bindings/signup_binding.dart';
import '../modules/signup/views/signup_view.dart';
import '../modules/workspace_setup/bindings/workspace_setup_binding.dart';
import '../modules/workspace_setup/views/workspace_setup_view.dart';
import '../modules/main_screen/bindings/main_screen_binding.dart';
import '../modules/main_screen/views/main_screen_view.dart';
import '../modules/crops/presentation/crop_list_page.dart';
import '../modules/crops/presentation/crop_controller.dart';
import '../modules/crops/data/crop_repository.dart';
import '../../database/app_database.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.welcome;

  static final routes = [
    GetPage(
      name: Routes.welcome,
      page: () => const WelcomeView(),
      binding: WelcomeBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.signup,
      page: () => const SignupView(),
      binding: SignupBinding(),
    ),
    GetPage(
      name: Routes.workspaceSetup,
      page: () => const WorkspaceSetupView(),
      binding: WorkspaceSetupBinding(),
    ),
    GetPage(
      name: Routes.crops,
      page: () => const CropListPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<CropController>()) {
          Get.put<CropController>(CropController(CropRepository(Get.find<AppDatabase>())));
        }
      }),
    ),
    GetPage(
      name: Routes.mainScreen,
      page: () => const MainScreenView(),
      binding: MainScreenBinding(),
    ),
  ];
}

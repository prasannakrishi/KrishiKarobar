import 'dart:ui';

import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';

class WelcomeController extends GetxController {
  final currentLocale = Rx<Locale>(const Locale('en', 'US'));

  void changeLanguage(String languageCode, String countryCode) {
    final newLocale = Locale(languageCode, countryCode);
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }

  void handleGetStarted() {
    // Navigate to login screen - user will create account or login
    // Account existence check will be done in login controller on web
    Get.toNamed(Routes.login);
  }
}
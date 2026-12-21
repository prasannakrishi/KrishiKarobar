import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/core/services/auth/auth_service.dart';

class WelcomeController extends GetxController {
  final currentLocale = Rx<Locale>(const Locale('en', 'US'));
  final AuthService _authService = AuthService();

  void changeLanguage(String languageCode, String countryCode) {
    final newLocale = Locale(languageCode, countryCode);
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }

  void handleGetStarted() async {
    // Web version: Always navigate to login (online auth required)
    // No local account check - user must authenticate via backend
    if (kIsWeb) {
      Get.toNamed(Routes.login);
      return;
    }

    // Android: Check if account exists locally
    final hasAccounts = await _authService.hasAnyAccount();

    if (!hasAccounts) {
      // No local account - navigate to login which will show warning and suggest signup
      Get.toNamed(Routes.login);
    } else {
      // Account exists - navigate to login for authentication
      Get.toNamed(Routes.login);
    }
  }
}

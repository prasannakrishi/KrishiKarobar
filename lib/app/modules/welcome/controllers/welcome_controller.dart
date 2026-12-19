import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/database/app_database.dart';

class WelcomeController extends GetxController {
  final currentLocale = Rx<Locale>(const Locale('en', 'US'));

  void changeLanguage(String languageCode, String countryCode) {
    final newLocale = Locale(languageCode, countryCode);
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }

  Future<void> handleGetStarted() async {
    // Initialize AppDatabase if not registered
    if (!Get.isRegistered<AppDatabase>()) {
      Get.put<AppDatabase>(AppDatabase());
    }
    final db = Get.find<AppDatabase>();
    final accountCount = await db.select(db.accounts).get();

    if (accountCount.isNotEmpty) {
      // Accounts exist, navigate to main screen
      Get.offAllNamed(Routes.mainScreen);
    } else {
      // No accounts, go to login/signup
      Get.toNamed(Routes.login);
    }
  }
}
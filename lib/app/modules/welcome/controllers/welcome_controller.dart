import 'dart:ui';
import 'package:get/get.dart';

class WelcomeController extends GetxController {
  final currentLocale = Rx<Locale>(const Locale('en', 'US'));

  void changeLanguage(String languageCode, String countryCode) {
    final newLocale = Locale(languageCode, countryCode);
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }
}

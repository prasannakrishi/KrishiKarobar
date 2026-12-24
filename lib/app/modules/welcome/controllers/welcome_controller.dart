import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/core/services/auth/auth_service.dart';

class WelcomeController extends GetxController {
  final currentLocale = Rx<Locale>(const Locale('en', 'US'));
  final AuthService _authService = AuthService();
  final _isProcessing = RxBool(false);

  bool get isProcessing => _isProcessing.value;

  @override
  void onInit() {
    super.onInit();
    // Auto-navigate on init if user has existing account
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndAutoNavigate();
    });
  }

  void changeLanguage(String languageCode, String countryCode) {
    final newLocale = Locale(languageCode, countryCode);
    currentLocale.value = newLocale;
    Get.updateLocale(newLocale);
  }

  /// Check if we should auto-navigate based on existing account
  /// If user already signed up/login once → auto-login to Main screen (show loading)
  /// Else (no account) → route to login screen
  Future<void> _checkAndAutoNavigate() async {
    if (kIsWeb) {
      // Web version: No local account check - navigate to login
      Get.offAllNamed(Routes.login);
      return;
    }

    // Android: Check if account exists locally
    final hasAccounts = await _authService.hasAnyAccount();

    if (hasAccounts) {
      // Account exists - show loading, then navigate to main screen (auto-login)
      _isProcessing.value = true;
      await Future.delayed(const Duration(milliseconds: 500));
      _isProcessing.value = false;
      Get.offAllNamed(Routes.mainScreen);
    } else {
      // No account exists - navigate to login screen
      Get.offAllNamed(Routes.login);
    }
  }

  /// Handle Get Started button press
  /// If account exists: show loading, then navigate to main screen (auto-login)
  /// If no account: navigate to login screen
  void handleGetStarted() async {
    _isProcessing.value = true;

    if (kIsWeb) {
      // Web version: Always navigate to login (online auth required)
      await Future.delayed(const Duration(milliseconds: 300));
      _isProcessing.value = false;
      Get.toNamed(Routes.login);
      return;
    }

    // Android: Check if account exists locally
    final hasAccounts = await _authService.hasAnyAccount();

    if (!hasAccounts) {
      // No local account - navigate to login which will show warning and suggest signup
      _isProcessing.value = false;
      Get.toNamed(Routes.login);
    } else {
      // Account exists - show loading, then navigate to main screen (auto-login)
      await Future.delayed(const Duration(milliseconds: 500));
      _isProcessing.value = false;
      Get.toNamed(Routes.mainScreen);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/app/core/services/pin_service.dart';
import 'package:krishikarobar/database/app_database.dart';

class LoginController extends GetxController {
  final mobileNumberController = TextEditingController();
  final pinController = TextEditingController();
  final PinService _pinService = PinService();

  final _mobileNumber = RxString('');
  final _isLoggingIn = RxBool(false);
  final _errorMessage = RxString('');

  String get mobileNumber => _mobileNumber.value;
  bool get isLoggingIn => _isLoggingIn.value;
  String get errorMessage => _errorMessage.value;

  @override
  void onInit() {
    super.onInit();
    _checkSession();
  }

  @override
  void onClose() {
    mobileNumberController.clear();
    pinController.clear();
    super.onClose();
  }

  void setMobileNumber(String value) {
    _mobileNumber.value = value;
    _errorMessage.value = '';
  }

  void setPin(String value) {
    if (value.isEmpty) {
      _errorMessage.value = 'enter_valid_pin'.tr;
    } else {
      _errorMessage.value = '';
    }
  }

  Future<void> _checkSession() async {
    try {
      final db = Get.find<AppDatabase>();
      final account = await (db.select(db.accounts)
            ..where((t) => t.isDefaultOrganization.equals(true))
            ..limit(1))
          .getSingleOrNull();

      if (account != null) {
        Get.offAllNamed(Routes.mainScreen);
      }
    } catch (e) {
      // If database query fails, stay on login screen - user will need to login/signup
      // This ensures the login screen remains visible for new users
    }
  }

  Future<void> login() async {
    if (_isLoggingIn.value) return;

    _isLoggingIn.value = true;
    _errorMessage.value = '';

    if (_pinService.isLockedOut) {
      _errorMessage.value = 'account_locked'.tr;
      _isLoggingIn.value = false;
      return;
    }

    if (mobileNumberController.text.trim().isEmpty) {
      _errorMessage.value = 'enter_mobile_number'.tr;
      _isLoggingIn.value = false;
      return;
    }

    if (pinController.text.length != 6) {
      _errorMessage.value = 'enter_valid_pin'.tr;
      _isLoggingIn.value = false;
      return;
    }

    try {
      final db = Get.find<AppDatabase>();
      final mobileNumber = _normalizeMobileNumber(mobileNumberController.text);
      final account = await (db.select(db.accounts)
            ..where((t) => t.mobileNumber.equals(mobileNumber))
            ..limit(1))
        .getSingleOrNull();

      if (account == null) {
        // No account found - show warning and navigate to signup
        Get.snackbar(
          'warning'.tr,
          'no_account_found_navigate_signup'.tr,
          backgroundColor: Colors.orange.withValues(alpha: 0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
          margin: const EdgeInsets.only(bottom: 20),
        );
        // Navigate to signup for new account creation
        Get.toNamed(Routes.signup);
        _isLoggingIn.value = false;
        return;
      }

      final isPinValid = _pinService.verifyPin(
        pinController.text,
        account.pinHash,
        account.pinSalt,
      );

      if (isPinValid) {
        _pinService.resetFailedAttempts();
        Get.offAllNamed(Routes.mainScreen);
      } else {
        _pinService.recordFailedAttempt();
        if (_pinService.isLockedOut) {
          _errorMessage.value = 'account_locked'.tr;
        } else {
          _errorMessage.value = 'invalid_pin'.tr;
        }
        _isLoggingIn.value = false;
      }
    } catch (e) {
      _errorMessage.value = 'login_error'.tr;
      _isLoggingIn.value = false;
    }
  }

  void navigateToSignup() {
    Get.toNamed(Routes.signup);
  }

  String _normalizeMobileNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '977$digits';
    }
    if (digits.startsWith('977') && digits.length == 13) {
      return digits;
    }
    return digits;
  }
}
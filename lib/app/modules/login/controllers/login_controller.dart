import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/core/services/auth/auth_service.dart';

class LoginController extends GetxController {
  final mobileNumberController = TextEditingController();
  final pinController = TextEditingController();
  final AuthService _authService = AuthService();

  final _mobileNumber = RxString('');
  final _isLoggingIn = RxBool(false);
  final _errorMessage = RxString('');
  final _mobileError = RxString('');
  final _pinError = RxString('');
  final _obscurePin = RxBool(true);

  String get mobileNumber => _mobileNumber.value;
  bool get isLoggingIn => _isLoggingIn.value;
  String get errorMessage => _errorMessage.value;
  String get mobileError => _mobileError.value;
  String get pinError => _pinError.value;
  bool get obscurePin => _obscurePin.value;

  void togglePinVisibility() {
    _obscurePin.value = !_obscurePin.value;
  }

  @override
  void onInit() {
    super.onInit();
    _checkSession();
    _checkLoginDetailsExist();
  }

  @override
  void onClose() {
    mobileNumberController.clear();
    pinController.clear();
    super.onClose();
  }

  void setMobileNumber(String value) {
    _mobileNumber.value = value;
    _mobileError.value = '';
    _errorMessage.value = '';
  }

  void setPin(String value) {
    _pinError.value = '';
    _errorMessage.value = '';
  }

  Future<void> _checkSession() async {
    // Web version: Always start fresh (online auth required)
    // No local session to check - authentication is always via backend
    try {
      // Check for existing session/local account (Android only)
      if (!_authService.requiresInternet) {
        // If no account exists, stay on login screen
        // Warning will be shown in _checkLoginDetailsExist()
      }
      // For web, we stay on login screen - session is managed by Supabase
    } catch (e) {
      // Silently handle - stay on login screen
    }
  }

  Future<void> _checkLoginDetailsExist() async {
    // For web, we don't check local accounts - always show login
    // Android users get the warning if no account exists
    if (!_authService.requiresInternet) {
      await _authService.checkAndShowAccountWarning();
    }
  }

  Future<void> login() async {
    if (_isLoggingIn.value) return;

    _isLoggingIn.value = true;
    _errorMessage.value = '';
    _mobileError.value = '';
    _pinError.value = '';

    // Validate mobile number
    if (mobileNumberController.text.trim().isEmpty) {
      _mobileError.value = 'enter_mobile_number'.tr;
    }

    // Validate PIN
    if (pinController.text.isEmpty) {
      _pinError.value = 'enter_valid_pin'.tr;
    }

    // If there are validation errors, don't proceed with login
    if (_mobileError.value.isNotEmpty || _pinError.value.isNotEmpty) {
      _isLoggingIn.value = false;
      return;
    }

    try {
      final result = await _authService.login(
        mobileNumber: mobileNumberController.text,
        pin: pinController.text,
      );

      if (result.success) {
        _authService.resetFailedAttempts();

        // Navigate to main screen
        if (result.accountId != null) {
          // Android: Navigate to main screen with account ID
          Get.offAllNamed(Routes.mainScreen);
        } else {
          // Web: Session is managed by backend, navigate to main screen
          // Token is stored securely (web auth handled by backend)
          Get.offAllNamed(Routes.mainScreen);
        }
      } else {
        if (result.message != null) {
          // Map backend message to user-friendly message
          switch (result.message) {
            case 'login_number_pin_incorrect':
              _errorMessage.value = 'login_number_pin_incorrect'.tr;
              break;
            case 'account_locked':
              _errorMessage.value = 'account_locked'.tr;
              break;
            case 'no_internet_connection':
              _errorMessage.value = 'no_internet_connection'.tr;
              break;
            case 'invalid_credentials':
              _errorMessage.value = 'login_number_pin_incorrect'.tr;
              break;
            default:
              _errorMessage.value = result.message!.tr;
          }
        }
        _isLoggingIn.value = false;
      }
    } catch (e) {
      _errorMessage.value = 'login_generic_error'.tr;
      _isLoggingIn.value = false;
    }
  }

  void navigateToSignup() {
    Get.toNamed(Routes.signup);
  }
}

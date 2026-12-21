import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/core/services/auth/auth_service.dart';

class SignupController extends GetxController {
  final fullNameController = TextEditingController();
  final mobileNumberController = TextEditingController();
  final pinController = TextEditingController();
  final confirmPinController = TextEditingController();

  final organizationNameController = TextEditingController();
  final registrationNumberController = TextEditingController();
  final addressController = TextEditingController();
  final landAreaController = TextEditingController();

  final AuthService _authService = AuthService();

  final _isCreating = RxBool(false);
  final _errorMessage = RxString('');
  final _step = RxInt(1);

  final _fullNameError = RxString('');
  final _mobileNumberError = RxString('');
  final _pinError = RxString('');
  final _confirmPinError = RxString('');
  final _fullNameFocusNode = FocusNode();
  final _mobileNumberFocusNode = FocusNode();
  final _pinFocusNode = FocusNode();
  final _confirmPinFocusNode = FocusNode();

  final selectedOrgType = RxString('individual');
  final selectedLandUnit = RxString('Kattha');
  final selectedFarmTypes = <String>[].obs;

  final orgTypes = ['individual', 'organization', 'cooperative', 'partnership'];
  final landUnits = ['Kattha', 'Bigha', 'Ropani', 'Acre'];
  final farmTypesList = [
    'Crops / Grain',
    'Agri Machinery',
    'Vegetables',
    'Livestock',
    'Poultry',
    'Fishery',
  ];

  bool get isCreating => _isCreating.value;
  String get errorMessage => _errorMessage.value;
  int get step => _step.value;
  String get fullNameError => _fullNameError.value;
  String get mobileNumberError => _mobileNumberError.value;
  String get pinError => _pinError.value;
  String get confirmPinError => _confirmPinError.value;
  set step(int value) => _step.value = value;

  @override
  void onClose() {
    fullNameController.dispose();
    mobileNumberController.dispose();
    pinController.dispose();
    confirmPinController.dispose();
    organizationNameController.dispose();
    registrationNumberController.dispose();
    addressController.dispose();
    landAreaController.dispose();
    _fullNameFocusNode.dispose();
    _mobileNumberFocusNode.dispose();
    _pinFocusNode.dispose();
    _confirmPinFocusNode.dispose();
    super.onClose();
  }

  void nextStep() {
    if (_step.value < 3) {
      if (_validateCurrentStep()) {
        _step.value++;
      }
    }
  }

  void previousStep() {
    if (_step.value > 1) {
      _step.value--;
    } else {
      Get.back();
    }
  }

  bool _validateCurrentStep() {
    _errorMessage.value = '';
    _fullNameError.value = '';
    _mobileNumberError.value = '';
    _pinError.value = '';
    _confirmPinError.value = '';

    if (_step.value == 1) {
      if (fullNameController.text.trim().isEmpty) {
        _fullNameError.value = 'enter_full_name'.tr;
        _errorMessage.value = 'enter_full_name'.tr;
        return false;
      }
      if (mobileNumberController.text.trim().isEmpty) {
        _mobileNumberError.value = 'enter_mobile_number'.tr;
        _errorMessage.value = 'enter_mobile_number'.tr;
        return false;
      }
      if (pinController.text.length < 4) {
        _pinError.value = 'enter_valid_pin'.tr;
        _errorMessage.value = 'enter_valid_pin'.tr;
        return false;
      }
      if (pinController.text != confirmPinController.text) {
        _confirmPinError.value = 'pin_mismatch'.tr;
        _errorMessage.value = 'pin_mismatch'.tr;
        return false;
      }
    } else if (_step.value == 2) {
      if (organizationNameController.text.trim().isEmpty) {
        _errorMessage.value = 'enter_org_name'.tr;
        return false;
      }
      if (addressController.text.trim().isEmpty) {
        _errorMessage.value = 'enter_address'.tr;
        return false;
      }
    }
    return true;
  }

  void clearFullNameError() {
    _fullNameError.value = '';
  }

  void clearMobileNumberError() {
    _mobileNumberError.value = '';
  }

  void clearPinError() {
    _pinError.value = '';
  }

  void clearConfirmPinError() {
    _confirmPinError.value = '';
  }

  void toggleFarmType(String type) {
    if (selectedFarmTypes.contains(type)) {
      selectedFarmTypes.remove(type);
    } else {
      selectedFarmTypes.add(type);
    }
  }

  Future<void> createAccount() async {
    if (_isCreating.value) return;

    _errorMessage.value = '';
    _isCreating.value = true;

    try {
      final result = await _authService.registerAccount(
        fullName: fullNameController.text.trim(),
        mobileNumber: mobileNumberController.text.trim(),
        pin: pinController.text,
        organizationName: organizationNameController.text.trim(),
        organizationType: selectedOrgType.value,
        address: addressController.text.trim(),
        landArea: double.tryParse(landAreaController.text) ?? 0.0,
        landUnit: selectedLandUnit.value,
        farmTypes: List.from(selectedFarmTypes),
      );

      if (result.success) {
        Get.offAllNamed(Routes.mainScreen);
      } else {
        // Map error message to user-friendly message
        if (result.errorMessage != null && result.errorMessage!.isNotEmpty) {
          final msg = result.errorMessage!;
          switch (msg) {
            case 'account_exists':
            case 'duplicate':
              _errorMessage.value = 'account_exists'.tr;
              break;
            case 'no_internet_connection':
              _errorMessage.value = 'no_internet_connection'.tr;
              break;
            default:
              _errorMessage.value = msg.tr;
          }
        } else {
          _errorMessage.value = 'signup_generic_error'.tr;
        }
        _isCreating.value = false;
        return;
      }
    } catch (e) {
      _errorMessage.value = 'signup_generic_error'.tr;
    } finally {
      _isCreating.value = false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/app/core/services/pin_service.dart';
import 'package:krishikarobar/database/app_database.dart';
import 'package:drift/drift.dart' as drift;

class SignupController extends GetxController {
  final fullNameController = TextEditingController();
  final mobileNumberController = TextEditingController();
  final pinController = TextEditingController();
  final confirmPinController = TextEditingController();

  final organizationNameController = TextEditingController();
  final registrationNumberController = TextEditingController();
  final addressController = TextEditingController();
  final landAreaController = TextEditingController();

  final PinService _pinService = PinService();

  final _isCreating = RxBool(false);
  final _errorMessage = RxString('');
  final _step = RxInt(1);

  final selectedOrgType = RxString('Pvt. Ltd.');
  final selectedLandUnit = RxString('Kattha');
  final selectedFarmTypes = <String>[].obs;

  final orgTypes = ['Pvt. Ltd.', 'Individual Farm', 'Cooperative', 'Partnership'];
  final landUnits = ['Kattha', 'Bigha', 'Ropani', 'Acre'];
  final farmTypesList = ['Crops / Grain', 'Agri Machinery', 'Vegetables', 'Livestock', 'Poultry', 'Fishery'];

  bool get isCreating => _isCreating.value;
  String get errorMessage => _errorMessage.value;
  int get step => _step.value;
  set step(int value) => _step.value = value;

  @override
  void onInit() {
    super.onInit();
  }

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
    if (_step.value == 1) {
      if (fullNameController.text.trim().isEmpty) {
        _errorMessage.value = 'Enter full name';
        return false;
      }
      if (mobileNumberController.text.trim().isEmpty) {
        _errorMessage.value = 'Enter mobile number';
        return false;
      }
      if (pinController.text.length < 4) {
        _errorMessage.value = 'PIN must be at least 4 digits';
        return false;
      }
      if (pinController.text != confirmPinController.text) {
        _errorMessage.value = 'PINs do not match';
        return false;
      }
    } else if (_step.value == 2) {
      if (organizationNameController.text.trim().isEmpty) {
        _errorMessage.value = 'Enter organization name';
        return false;
      }
      if (addressController.text.trim().isEmpty) {
        _errorMessage.value = 'Enter address';
        return false;
      }
    }
    return true;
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

    _isCreating.value = true;
    _errorMessage.value = '';

    final mobileNumber = _normalizeMobileNumber(mobileNumberController.text);

    try {
      final db = Get.find<AppDatabase>();

      final existingAccount = await (db.select(db.accounts)
            ..where((t) => t.mobileNumber.equals(mobileNumber))
            ..limit(1))
        .getSingleOrNull();

      if (existingAccount != null) {
        _errorMessage.value = 'Account already exists for this number';
        _isCreating.value = false;
        return;
      }

      final salt = _pinService.generateSalt();
      final pinHash = _pinService.hashPin(pinController.text, salt);

      await db.into(db.accounts).insert(AccountsCompanion(
        mobileNumber: drift.Value(mobileNumber),
        accountName: drift.Value(fullNameController.text),
        accountType: drift.Value(selectedOrgType.value),
        address: drift.Value(addressController.text),
        isDefaultOrganization: drift.Value(true),
        pinHash: drift.Value(pinHash),
        pinSalt: drift.Value(salt),
      ));

      Get.offAllNamed(Routes.mainScreen);
    } catch (e) {
      _errorMessage.value = 'Error creating account';
    } finally {
      _isCreating.value = false;
    }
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
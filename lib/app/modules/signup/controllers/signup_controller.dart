import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/app/core/services/pin_service.dart';
import 'package:krishikarobar/database/app_database.dart';
import 'package:drift/drift.dart' as drift;

class SignupController extends GetxController {
  late TextEditingController mobileNumberController;
  late TextEditingController pinController1;
  late TextEditingController pinController2;
  late TextEditingController pinController3;

  final PinService _pinService = PinService();

  final _accountType = Rx<AccountType>(AccountType.individual);
  final _organizationNameController = TextEditingController();
  final _isCreating = RxBool(false);
  final _errorMessage = RxString('');
  final _step = RxInt(1);

  static const int _stepAccountType = 1;
  static const int _stepOrgName = 2;
  static const int _stepPin = 3;

  AccountType get accountType => _accountType.value;
  bool get isCreating => _isCreating.value;
  String get errorMessage => _errorMessage.value;
  int get step => _step.value;
  set step(int value) => _step.value = value;
  TextEditingController get organizationNameController => _organizationNameController;

  @override
  void onInit() {
    super.onInit();
    mobileNumberController = TextEditingController();
    pinController1 = TextEditingController();
    pinController2 = TextEditingController();
    pinController3 = TextEditingController();
  }

  @override
  void onClose() {
    mobileNumberController.dispose();
    pinController1.dispose();
    pinController2.dispose();
    pinController3.dispose();
    _organizationNameController.dispose();
    super.onClose();
  }

  void setAccountType(String type) {
    if (type == AccountType.organization.name) {
      _accountType.value = AccountType.organization;
      _step.value = _stepOrgName;
    } else {
      _accountType.value = AccountType.individual;
      _step.value = _stepPin;
    }
  }

  void setOrganizationName(String value) {
    _organizationNameController.text = value;
    _errorMessage.value = '';
  }

  void nextStep() {
    if (_step.value < 3) {
      _step.value++;
    }
  }

  void previousStep() {
    if (_step.value > 1) {
      _step.value--;
      if (_step.value == _stepAccountType) {
        _accountType.value = AccountType.individual;
      }
      if (_step.value == _stepPin) {
        pinController1.clear();
        pinController2.clear();
        pinController3.clear();
      }
    } else {
      Get.back();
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

  Future<void> createAccount() async {
    if (_isCreating.value) return;

    _isCreating.value = true;
    _errorMessage.value = '';

    if (_pinService.isLockedOut) {
      _errorMessage.value = 'account_locked'.tr;
      _isCreating.value = false;
      return;
    }

    if (mobileNumberController.text.trim().isEmpty) {
      _errorMessage.value = 'enter_mobile_number'.tr;
      _isCreating.value = false;
      return;
    }

    final pin = '${pinController1.text}${pinController2.text}${pinController3.text}';
    if (pin.length != 6) {
      _errorMessage.value = 'enter_valid_pin'.tr;
      _isCreating.value = false;
      return;
    }

    if (_accountType.value == AccountType.organization && _organizationNameController.text.trim().isEmpty) {
      _errorMessage.value = 'enter_org_name'.tr;
      _isCreating.value = false;
      return;
    }

    final mobileNumber = _normalizeMobileNumber(mobileNumberController.text);

    try {
      final db = Get.find<AppDatabase>();

      final existingAccount = await (db.select(db.accounts)
            ..where((t) => t.mobileNumber.equals(mobileNumber))
            ..limit(1))
        .getSingleOrNull();

      if (existingAccount != null) {
        _errorMessage.value = 'account_exists'.tr;
        _isCreating.value = false;
        return;
      }

      final salt = _pinService.generateSalt();
      final pinHash = _pinService.hashPin(pin, salt);

      if (_accountType.value == AccountType.organization) {
        await db.into(db.accounts).insert(AccountsCompanion(
          id: drift.Value.absent(),
          mobileNumber: drift.Value(mobileNumber),
          accountName: drift.Value('User'),
          accountType: drift.Value(AccountType.organization.name),
          address: drift.Value(''),
          isDefaultOrganization: drift.Value(true),
          pinHash: drift.Value(pinHash),
          pinSalt: drift.Value(salt),
        ));
      } else {
        await db.into(db.accounts).insert(AccountsCompanion(
          id: drift.Value.absent(),
          mobileNumber: drift.Value(mobileNumber),
          accountName: drift.Value('User'),
          accountType: drift.Value(AccountType.individual.name),
          address: drift.Value(''),
          isDefaultOrganization: drift.Value(false),
          pinHash: drift.Value(pinHash),
          pinSalt: drift.Value(salt),
        ));
      }

      Get.offAllNamed(Routes.mainScreen);
    } catch (e) {
      _errorMessage.value = 'signup_error'.tr;
    } finally {
      _isCreating.value = false;
    }
  }

  void completeSignup() {
    createAccount();
  }

  void resetForm() {
    _step.value = 1;
    pinController1.clear();
    pinController2.clear();
    pinController3.clear();
    _organizationNameController.clear();
    _accountType.value = AccountType.individual;
  }
}

enum AccountType { individual, organization }
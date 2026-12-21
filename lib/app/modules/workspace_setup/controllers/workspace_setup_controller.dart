import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishikarobar/app/routes/app_routes.dart';
import 'package:krishikarobar/database/app_database.dart';
import 'package:drift/drift.dart' as drift;

class WorkspaceSetupController extends GetxController {
  final workspaceNameController = TextEditingController();
  final _isSettingUp = RxBool(false);
  final _isAccountInitialized = RxBool(false);
  final _errorMessages = RxList<String>();

  bool get isSettingUp => _isSettingUp.value;
  bool get isAccountInitialized => _isAccountInitialized.value;
  List<String> get errorMessages => _errorMessages;

  @override
  void onInit() {
    super.onInit();
    _checkAccountAndWorkspaces();
  }

  @override
  void onClose() {
    workspaceNameController.dispose();
    super.onClose();
  }

  Future<void> _checkAccountAndWorkspaces() async {
    final db = Get.find<AppDatabase>();

    final account =
        await (db.select(db.accounts)
              ..where((t) => t.isDefaultOrganization.equals(true))
              ..limit(1))
            .getSingleOrNull();

    if (account == null) {
      _isAccountInitialized.value = false;
      return;
    }

    _isAccountInitialized.value = true;

    final workspaces = await (db.select(db.workspaces)).get();
    if (workspaces.isNotEmpty) {
      Get.offAllNamed(Routes.mainScreen);
    }
  }

  Future<void> setupWorkspace() async {
    if (_isSettingUp.value) return;

    _isSettingUp.value = true;
    _errorMessages.clear();

    if (workspaceNameController.text.trim().isEmpty) {
      _errorMessages.assignAll(['workspace_name_required'.tr]);
      _isSettingUp.value = false;
      return;
    }

    try {
      final db = Get.find<AppDatabase>();

      final account =
          await (db.select(db.accounts)
                ..where((t) => t.isDefaultOrganization.equals(true))
                ..limit(1))
              .getSingleOrNull();

      if (account == null) {
        _errorMessages.assignAll(['account_not_found'.tr]);
        _isSettingUp.value = false;
        return;
      }

      await db
          .into(db.workspaces)
          .insert(
            WorkspacesCompanion(
              id: const drift.Value.absent(),
              name: drift.Value(workspaceNameController.text.trim()),
              localOwnerId: drift.Value(account.id),
              activityCategories: drift.Value(0),
              createdAt: drift.Value(DateTime.now()),
            ),
          );

      Get.offAllNamed(Routes.mainScreen);
    } catch (e) {
      _errorMessages.assignAll(['setup_error'.tr]);
    } finally {
      _isSettingUp.value = false;
    }
  }

  void skipWorkspaceSetup() {
    Get.offAllNamed(Routes.mainScreen);
  }
}

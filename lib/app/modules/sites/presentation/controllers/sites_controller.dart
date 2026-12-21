import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../domain/entities/site.dart';
import '../../domain/repositories/sites_repository.dart';

class SitesController extends GetxController {
  SitesController(this._repository);

  final SitesRepository _repository;
  final sites = <Site>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSites();
  }

  Future<void> loadSites() async {
    isLoading.value = true;
    try {
      sites.assignAll(await _repository.getSites());
    } catch (error, stackTrace) {
      debugPrint('[SitesController.loadSites] ERROR: $error');
      debugPrintStack(
        label: '[SitesController.loadSites] STACK TRACE',
        stackTrace: stackTrace,
      );
      Get.snackbar('sites_error'.tr, error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> save(SiteDraft draft, {String? siteId}) async {
    if (isSaving.value) return false;
    isSaving.value = true;
    try {
      if (siteId == null) {
        await _repository.createSite(draft);
      } else {
        await _repository.updateSite(siteId, draft);
      }
      await loadSites();
      return true;
    } catch (error, stackTrace) {
      debugPrint('[SitesController.save] ERROR: $error');
      debugPrintStack(
        label: '[SitesController.save] STACK TRACE',
        stackTrace: stackTrace,
      );
      Get.snackbar('sites_error'.tr, error.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}

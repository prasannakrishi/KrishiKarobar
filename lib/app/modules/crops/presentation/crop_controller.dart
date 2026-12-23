import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../data/crop_repository.dart';
import '../domain/crop.dart';

class CropController extends GetxController {
  CropController(this._repository);
  final CropRepository _repository;

  final crops = <Crop>[].obs;
  final categories = <CropCategory>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repository.getCrops(),
        _repository.getCategories(),
      ]);
      crops.assignAll(results[0] as List<Crop>);
      categories.assignAll(results[1] as List<CropCategory>);
    } catch (error, stackTrace) {
      debugPrint('[CropController.load] $error\n$stackTrace');
      Get.snackbar('Crop List', 'Could not load crops: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> save(CropDraft draft, {String? cropId}) async {
    if (isSaving.value) return false;
    isSaving.value = true;
    try {
      await _repository.saveCrop(draft, cropId: cropId);
      await load();
      return true;
    } catch (error) {
      Get.snackbar('Could not save crop', error.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> archive(Crop crop) async {
    try {
      await _repository.archiveCrop(crop.id);
      await load();
    } catch (error) {
      Get.snackbar('Could not archive crop', error.toString());
    }
  }

  Future<void> addCategory(String name) async {
    await _repository.createCategory(name);
    categories.assignAll(await _repository.getCategories());
  }

  Future<bool> removeCategory(CropCategory category) async {
    try {
      await _repository.deleteCategory(category.id);
      categories.assignAll(await _repository.getCategories());
      return true;
    } catch (_) {
      Get.snackbar('Category in use', 'Move its crops to another category before deleting it.');
      return false;
    }
  }
}

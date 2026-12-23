import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/expense_categories_repository.dart';
import '../domain/expense_category.dart';

class ExpenseCategoriesController extends GetxController {
  ExpenseCategoriesController(this._repository);
  final ExpenseCategoriesRepository _repository;

  final categories = <ExpenseCategory>[].obs;
  final isLoading = false.obs;
  final searchController = TextEditingController();
  final searchText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      categories.assignAll(await _repository.getCategories(search: searchText.value));
    } catch (error) {
      Get.snackbar('Expenses Categories', error.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> save({
    String? id,
    required String name,
    String? description,
    String? iconIdentifier,
    String? imagePath,
  }) async {
    try {
      await _repository.save(
        id: id,
        name: name,
        description: description,
        iconIdentifier: iconIdentifier,
        imagePath: imagePath,
      );
      await load();
      return true;
    } catch (error) {
      Get.snackbar('Unable to save category', error.toString());
      return false;
    }
  }

  Future<void> archive(ExpenseCategory category) async {
    try {
      await _repository.archive(category.id);
      await load();
      Get.snackbar('Category archived', category.name);
    } catch (error) {
      Get.snackbar('Unable to archive category', error.toString());
    }
  }

  void onSearchChanged(String value) {
    searchText.value = value;
    load();
  }
}

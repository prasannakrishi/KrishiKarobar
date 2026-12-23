import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/expense_categories_controller.dart';
import '../domain/expense_category.dart';
import 'expense_category_form_page.dart';

class ExpenseCategoriesPage extends GetView<ExpenseCategoriesController> {
  const ExpenseCategoriesPage({super.key});

  static const _iconMap = <String, IconData>{
    'agriculture': Icons.agriculture_outlined,
    'grass': Icons.grass_outlined,
    'water': Icons.water_drop_outlined,
    'science': Icons.science_outlined,
    'build': Icons.build_outlined,
    'payments': Icons.payments_outlined,
    'local_shipping': Icons.local_shipping_outlined,
    'pets': Icons.pets_outlined,
    'home': Icons.home_work_outlined,
    'inventory': Icons.inventory_2_outlined,
    'more': Icons.category_outlined,
  };

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search category name or description',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: Obx(() => controller.searchText.value.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.searchController.clear();
                    controller.onSearchChanged('');
                  },
                )),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          isDense: true,
        ),
      ),
    ),
    Expanded(
      child: Obx(() {
        if (controller.isLoading.value && controller.categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.categories.isEmpty) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(controller.searchText.value.isEmpty ? Icons.category_outlined : Icons.search_off,
                  size: 52, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              Text(controller.searchText.value.isEmpty ? 'No expense categories yet' : 'No matching categories',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(controller.searchText.value.isEmpty
                  ? 'Add a category to organize farm expenses.'
                  : 'Try another name or description.',
                  textAlign: TextAlign.center),
            ]),
          ));
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: controller.categories.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
            itemBuilder: (context, index) => _CategoryTile(
              category: controller.categories[index],
              onEdit: () => Get.to(() => ExpenseCategoryFormPage(category: controller.categories[index])),
              onArchive: () => _confirmArchive(context, controller.categories[index]),
              onAddSeason: () => _showSeasonUnavailable(context),
            ),
          ),
        );
      }),
    ),
  ]);

  Future<void> _confirmArchive(BuildContext context, ExpenseCategory category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive category?'),
        content: Text('${category.name} will be hidden from new expense entries. Existing records will remain unchanged.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Archive')),
        ],
      ),
    );
    if (confirmed == true) controller.archive(category);
  }

  void _showSeasonUnavailable(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Season connection unavailable'),
        content: const Text('Season and Expense Entry are not connected in this build yet. No season or expense record has been created.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.onEdit,
    required this.onArchive,
    required this.onAddSeason,
  });

  final ExpenseCategory category;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onAddSeason;

  @override
  Widget build(BuildContext context) {
    final icon = ExpenseCategoriesPage._iconMap[category.iconIdentifier] ?? Icons.category_outlined;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 48,
          height: 48,
          child: category.imagePath != null && File(category.imagePath!).existsSync()
              ? Image.file(File(category.imagePath!), fit: BoxFit.cover)
              : Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(icon, color: Theme.of(context).colorScheme.onPrimaryContainer),
                ),
        ),
      ),
      title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: category.description == null || category.description!.isEmpty
          ? null
          : Text(category.description!, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: PopupMenuButton<String>(
        tooltip: 'More options',
        onSelected: (value) {
          if (value == 'season') onAddSeason();
          if (value == 'edit') onEdit();
          if (value == 'archive') onArchive();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'season', child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.event_note_outlined), title: Text('Add Season'))),
          PopupMenuItem(value: 'edit', child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.edit_outlined), title: Text('Edit Category'))),
          PopupMenuItem(value: 'archive', child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.archive_outlined), title: Text('Archive Category'))),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'crop_controller.dart';

class CropCategoriesPage extends StatelessWidget {
  const CropCategoriesPage({super.key});

  Future<void> _addCategory(BuildContext context, CropController controller) async {
    final input = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Category'),
        content: TextField(
          controller: input,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Category name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, input.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    input.dispose();
    if (name != null && name.isNotEmpty) {
      try {
        await controller.addCategory(name);
      } catch (error) {
        Get.snackbar('Category', 'Could not add category: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CropController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Categories'),
        actions: [
          IconButton(
            tooltip: 'Add category',
            onPressed: () => _addCategory(context, controller),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Obx(() => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.categories.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          return ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(category.name),
            trailing: IconButton(
              tooltip: 'Delete category',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete category?'),
                    content: Text('Delete ${category.name}? Categories used by crops cannot be deleted.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (confirmed == true) {
                  if (category.id.startsWith('base_')) {
                    Get.snackbar('Protected category', 'Preloaded categories cannot be deleted.');
                  } else {
                    await controller.removeCategory(category);
                  }
                }
              },
            ),
          );
        },
      )),
    );
  }
}

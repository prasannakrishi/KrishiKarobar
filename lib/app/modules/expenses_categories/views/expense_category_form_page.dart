import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../controllers/expense_categories_controller.dart';
import '../domain/expense_category.dart';

class ExpenseCategoryFormPage extends StatefulWidget {
  const ExpenseCategoryFormPage({super.key, this.category});
  final ExpenseCategory? category;

  @override
  State<ExpenseCategoryFormPage> createState() => _ExpenseCategoryFormPageState();
}

class _ExpenseCategoryFormPageState extends State<ExpenseCategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();
  String? _icon;
  String? _imagePath;
  String? _newImagePath;
  bool _saving = false;
  bool _dirty = false;

  static const _icons = <String, IconData>{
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
  void initState() {
    super.initState();
    final category = widget.category;
    _name.text = category?.name ?? '';
    _description.text = category?.description ?? '';
    _icon = category?.iconIdentifier;
    _imagePath = category?.imagePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _chooseImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 88, maxWidth: 1600);
      if (picked == null) return;
      final appDir = await getApplicationDocumentsDirectory();
      final directory = Directory('${appDir.path}/expense_category_images');
      if (!await directory.exists()) await directory.create(recursive: true);
      final extension = picked.path.contains('.') ? picked.path.split('.').last : 'jpg';
      final target = '${directory.path}/${DateTime.now().microsecondsSinceEpoch}.$extension';
      await File(picked.path).copy(target);
      if (!mounted) {
        await File(target).delete();
        return;
      }
      setState(() {
        _newImagePath = target;
        _imagePath = target;
        _dirty = true;
      });
    } catch (error) {
      Get.snackbar('Image error', error.toString());
    }
  }

  Future<void> _showImageOptions() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(child: Wrap(children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Camera'),
          onTap: () { Navigator.pop(context); _chooseImage(ImageSource.camera); },
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Gallery'),
          onTap: () { Navigator.pop(context); _chooseImage(ImageSource.gallery); },
        ),
      ])),
    );
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty && _newImagePath == null) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your unsaved category changes will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
        ],
      ),
    ) ?? false;
    if (discard && _newImagePath != null) {
      final file = File(_newImagePath!);
      if (await file.exists()) await file.delete();
    }
    return discard;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final controller = Get.find<ExpenseCategoriesController>();
    final saved = await controller.save(
      id: widget.category?.id,
      name: _name.text,
      description: _description.text,
      iconIdentifier: _icon,
      imagePath: _imagePath,
    );
    if (saved && mounted) {
      final oldPath = widget.category?.imagePath;
      if (oldPath != null && oldPath != _imagePath) {
        final oldFile = File(oldPath);
        if (await oldFile.exists()) await oldFile.delete();
      }
      Get.back();
    } else if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_dirty && _newImagePath == null,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && await _confirmDiscard() && mounted) Get.back();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.category == null ? 'Add Expense Category' : 'Edit Expense Category')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            onChanged: () => _dirty = true,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: InkWell(
                    onTap: _showImageOptions,
                    borderRadius: BorderRadius.circular(72),
                    child: Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        image: _imagePath != null && File(_imagePath!).existsSync()
                            ? DecorationImage(image: FileImage(File(_imagePath!)), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _imagePath == null
                          ? Icon(Icons.camera_alt_outlined, size: 38, color: theme.colorScheme.onSurfaceVariant)
                          : Align(alignment: Alignment.bottomRight, child: CircleAvatar(
                              radius: 18, backgroundColor: theme.colorScheme.primary,
                              child: const Icon(Icons.edit, size: 17, color: Colors.white),
                            )),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Category icon (optional)', style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _icons.entries.map((entry) => ChoiceChip(
                    label: Icon(entry.value, size: 21),
                    selected: _icon == entry.key,
                    onSelected: (selected) => setState(() { _icon = selected ? entry.key : null; _dirty = true; }),
                  )).toList(),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Category name *', border: OutlineInputBorder()),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Category name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description (optional)', alignLabelWithHint: true, border: OutlineInputBorder()),
                ),
                const SizedBox(height: 28),
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: _saving ? null : () async { if (await _confirmDiscard() && mounted) Get.back(); },
                    child: const Text('Cancel'),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
                  )),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

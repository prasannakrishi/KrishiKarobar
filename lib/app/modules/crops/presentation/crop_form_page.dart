import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/crop.dart';
import 'crop_controller.dart';
import 'crop_categories_page.dart';

class CropFormPage extends StatefulWidget {
  const CropFormPage({super.key, this.crop});
  final Crop? crop;

  @override
  State<CropFormPage> createState() => _CropFormPageState();
}

class _CropFormPageState extends State<CropFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();
  String? _categoryId;
  String? _imagePath;
  String _iconEmoji = '🌱';
  bool _dirty = false;

  bool get _isEdit => widget.crop != null;

  @override
  void initState() {
    super.initState();
    final crop = widget.crop;
    _name.text = crop?.name ?? '';
    _description.text = crop?.description ?? '';
    _categoryId = crop?.categoryId;
    _imagePath = crop?.imagePath;
    _iconEmoji = crop?.iconEmoji ?? '🌱';
    _name.addListener(() => _dirty = true);
    _description.addListener(() => _dirty = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: Text('camera'.tr),
            onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text('gallery'.tr),
            onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.close),
            title: Text('cancel'.tr),
            onTap: () => Navigator.pop(sheetContext),
          ),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final selected = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1400,
      );
      if (selected == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final cropDirectory = Directory('${directory.path}/crop_images');
      await cropDirectory.create(recursive: true);
      final extension = selected.path.contains('.')
          ? selected.path.substring(selected.path.lastIndexOf('.'))
          : '.jpg';
      final target = File('${cropDirectory.path}/crop_${DateTime.now().microsecondsSinceEpoch}$extension');
      await selected.saveTo(target.path);
      if (!mounted) return;
      setState(() {
        _imagePath = target.path;
        _dirty = true;
      });
    } catch (error) {
      if (mounted) Get.snackbar('Crop image', error.toString());
    }
  }

  Future<bool> _confirmCancel() async {
    if (!_dirty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your unsaved crop details will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
        ],
      ),
    );
    return discard == true;
  }

  Future<void> _cancel() async {
    if (await _confirmCancel() && mounted) Get.back();
  }

  Future<void> _manageCategories() async {
    await Get.to(() => const CropCategoriesPage());
    if (!mounted) return;
    setState(() {
      if (_categoryId != null && !Get.find<CropController>().categories.any((item) => item.id == _categoryId)) {
        _categoryId = null;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await Get.find<CropController>().save(
      CropDraft(
        name: _name.text.trim(),
        categoryId: _categoryId!,
        description: _description.text.trim().isEmpty ? null : _description.text.trim(),
        iconEmoji: _iconEmoji,
        imagePath: _imagePath,
      ),
      cropId: widget.crop?.id,
    );
    if (saved && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CropController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'edit_crop'.tr : 'add_crop'.tr),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _cancel),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Center(
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _chooseImage,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: Border.all(color: Theme.of(context).dividerColor),
                    image: _imagePath != null && File(_imagePath!).existsSync()
                        ? DecorationImage(image: FileImage(File(_imagePath!)), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _imagePath == null || !File(_imagePath!).existsSync()
                      ? const Icon(Icons.camera_alt_outlined, size: 38)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Center(child: Text('tap_add_crop_image'.tr)),
            const SizedBox(height: 22),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: '${'crop_name'.tr} *', border: const OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty ? 'crop_name_required'.tr : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _categoryId,
              isExpanded: true,
              decoration: InputDecoration(labelText: '${'crop_category'.tr} *', border: const OutlineInputBorder()),
              items: controller.categories.map((category) => DropdownMenuItem(
                value: category.id,
                child: Text(category.name),
              )).toList(),
              onChanged: (value) => setState(() { _categoryId = value; _dirty = true; }),
              validator: (value) => value == null ? 'select_crop_category'.tr : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _manageCategories,
                icon: const Icon(Icons.category_outlined, size: 18),
                label: Text('manage_crop_categories'.tr),
              ),
            ),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(labelText: 'crop_description'.tr, border: const OutlineInputBorder(), alignLabelWithHint: true),
            ),
            const SizedBox(height: 14),
            Text('Crop icon', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['🌱','🌾','🌽','🍅','🥔','🥬','🍎','🥭','🌶️','🫘','🌼','🌹'].map((emoji) =>
                ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: _iconEmoji == emoji,
                  onSelected: (_) => setState(() { _iconEmoji = emoji; _dirty = true; }),
                ),
              ).toList(),
            ),
            const SizedBox(height: 28),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: _cancel, child: Text('cancel'.tr))),
              const SizedBox(width: 12),
              Expanded(child: Obx(() => FilledButton(
                onPressed: controller.isSaving.value ? null : _save,
                child: controller.isSaving.value
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text('save_crop'.tr),
              ))),
            ]),
          ],
        ),
      ),
    );
  }
}

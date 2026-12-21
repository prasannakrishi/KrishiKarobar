import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../domain/entities/site.dart';
import '../../domain/repositories/sites_repository.dart';
import '../controllers/sites_controller.dart';
import '../../../../../common/widgets/u_button.dart';
import '../../../../../common/widgets/u_text_field.dart';
import '../../../../../common/widgets/u_display_size.dart';
import '../../../../../utils/constants/sizes.dart';

class SiteFormPage extends StatefulWidget {
  const SiteFormPage({super.key, this.site});

  final Site? site;

  @override
  State<SiteFormPage> createState() => _SiteFormPageState();
}

class _SiteFormPageState extends State<SiteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _notes;
  late final TextEditingController _photoPath;
  final _farmTypes = <String>{};
  String? _areaUnit;
  String? _ownership;
  bool _dirty = false;

  static const _farmTypeOptions = <String>[
    'Crop', 'Fruit', 'Vegetable', 'Livestock', 'Dairy', 'Fish',
  ];
  static const _areaUnits = <String>[
    'Ropani', 'Aana', 'Paisa', 'Daam', 'Bigha', 'Kattha', 'Dhur', 'Acre', 'Hectare', 'Square Meter',
  ];

  bool get _isEdit => widget.site != null;

  @override
  void initState() {
    super.initState();
    final site = widget.site;
    _name = TextEditingController(text: site?.name ?? '');
    _area = TextEditingController(text: site?.area.toString() ?? '');
    _address = TextEditingController(text: site?.address ?? '');
    _latitude = TextEditingController(text: site?.latitude?.toString() ?? '');
    _longitude = TextEditingController(text: site?.longitude?.toString() ?? '');
    _notes = TextEditingController(text: site?.notes ?? '');
    _photoPath = TextEditingController(text: site?.coverPhotoPath ?? '');
    if (site != null) {
      _farmTypes.addAll(site.farmTypes);
      _areaUnit = site.areaUnit;
      _ownership = site.ownership;
    }
    for (final controller in [_name, _area, _address, _latitude, _longitude, _notes, _photoPath]) {
      controller.addListener(() => _dirty = true);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _notes.dispose();
    _photoPath.dispose();
    super.dispose();
  }

  Future<bool> _confirmCancel() async {
    if (!_dirty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('discard_changes'.tr),
        content: Text('discard_changes_message'.tr),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('keep_editing'.tr)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('discard'.tr)),
        ],
      ),
    );
    return discard == true;
  }

  Future<void> _cancel() async {
    if (await _confirmCancel() && mounted) Get.back();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final draft = SiteDraft(
      name: _name.text.trim(),
      farmTypes: _farmTypes.toList(),
      area: double.parse(_area.text.trim()),
      areaUnit: _areaUnit!,
      ownership: _ownership!,
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      latitude: double.tryParse(_latitude.text.trim()),
      longitude: double.tryParse(_longitude.text.trim()),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      coverPhotoPath: _photoPath.text.trim().isEmpty ? null : _photoPath.text.trim(),
    );
    final saved = await Get.find<SitesController>().save(draft, siteId: widget.site?.id);
    if (saved && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final size = UDisplaySizeController.instance.displaySize.value;
    return Scaffold(
      appBar: AppBar(
        title: Text((_isEdit ? 'edit_site' : 'add_site').tr),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _cancel),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(USizes.md),
          children: [
            Text('site_information'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: USizes.sm),
            UTextField(
              controller: _name,
              labelText: 'site_name'.tr,
              hintText: 'site_name_hint'.tr,
              required: true,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty ? 'site_name_required'.tr : null,
            ),
            const SizedBox(height: USizes.md),
            Text('farm_type'.tr, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: USizes.xs),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _farmTypeOptions.map((type) => FilterChip(
                label: Text(type.tr),
                selected: _farmTypes.contains(type),
                onSelected: (selected) => setState(() {
                  selected ? _farmTypes.add(type) : _farmTypes.remove(type);
                  _dirty = true;
                }),
              )).toList(),
            ),
            if (_farmTypes.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('farm_type_required'.tr, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: size.labelSize)),
              ),
            const SizedBox(height: USizes.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: UTextField(
                    controller: _area,
                    labelText: 'site_area'.tr,
                    required: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                    validator: (value) {
                      final area = double.tryParse(value ?? '');
                      return area == null || area <= 0 ? 'site_area_required'.tr : null;
                    },
                  ),
                ),
                const SizedBox(width: USizes.sm),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _areaUnit,
                    decoration: InputDecoration(labelText: 'area_unit'.tr, border: const OutlineInputBorder()),
                    items: _areaUnits.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
                    onChanged: (value) => setState(() { _areaUnit = value; _dirty = true; }),
                    validator: (value) => value == null ? 'area_unit_required'.tr : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: USizes.md),
            DropdownButtonFormField<String>(
              value: _ownership,
              decoration: InputDecoration(labelText: 'ownership'.tr, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'Owned', child: Text('owned'.tr)),
                DropdownMenuItem(value: 'Leased', child: Text('leased'.tr)),
                DropdownMenuItem(value: 'Shared', child: Text('shared'.tr)),
              ],
              onChanged: (value) => setState(() { _ownership = value; _dirty = true; }),
              validator: (value) => value == null ? 'ownership_required'.tr : null,
            ),
            const SizedBox(height: USizes.lg),
            Text('site_location'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: USizes.sm),
            UTextField(controller: _address, labelText: 'address'.tr, hintText: 'site_address_hint'.tr, maxLines: 2),
            const SizedBox(height: USizes.sm),
            Row(children: [
              Expanded(child: UTextField(controller: _latitude, labelText: 'latitude'.tr, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true))),
              const SizedBox(width: USizes.sm),
              Expanded(child: UTextField(controller: _longitude, labelText: 'longitude'.tr, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true))),
            ]),
            const SizedBox(height: USizes.lg),
            Text('additional_details'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: USizes.sm),
            UTextField(controller: _notes, labelText: 'notes'.tr, maxLines: 3, minLines: 2),
            const SizedBox(height: USizes.sm),
            UTextField(controller: _photoPath, labelText: 'cover_photo_reference'.tr, hintText: 'cover_photo_reference_hint'.tr),
            const SizedBox(height: USizes.xl),
            Row(children: [
              Expanded(child: UButton(text: 'cancel'.tr, style: UButtonStyle.outline, onPressed: _cancel)),
              const SizedBox(width: USizes.sm),
              Expanded(child: Obx(() => UButton(
                text: (Get.find<SitesController>().isSaving.value ? 'saving'.tr : (_isEdit ? 'update'.tr : 'save'.tr)),
                isLoading: Get.find<SitesController>().isSaving.value,
                onPressed: Get.find<SitesController>().isSaving.value || _farmTypes.isEmpty ? null : _submit,
              ))),
            ]),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';

import '../../domain/entities/site.dart';
import '../../domain/repositories/sites_repository.dart';
import '../controllers/sites_controller.dart';
import '../../../../../common/widgets/u_button.dart';
import '../../../../../common/widgets/u_text_field.dart';
import '../../../../../common/widgets/u_option_field.dart';
import '../../../../../utils/constants/sizes.dart';

class SiteFormPage extends StatefulWidget {
  const SiteFormPage({super.key, this.site});
  final Site? site;

  @override
  State<SiteFormPage> createState() => _SiteFormPageState();
}

class _SiteFormPageState extends State<SiteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _farmNumber, _area, _address, _latitude, _longitude, _notes, _photoPath;
  bool _isGettingLocation = false;
  final _imagePicker = ImagePicker();
  final _farmTypes = <String>{};
  String? _areaUnit;
  String? _ownership;
  bool _dirty = false;

  static const _farmTypeOptions = ['Crop', 'Fruit', 'Vegetable', 'Livestock', 'Dairy', 'Fish'];
  static const _areaUnits = ['Ropani', 'Aana', 'Paisa', 'Daam', 'Bigha', 'Kattha', 'Dhur', 'Acre', 'Hectare', 'Square Meter'];
  bool get _isEdit => widget.site != null;

  @override
  void initState() {
    super.initState();
    final site = widget.site;
    _name = TextEditingController(text: site?.name ?? '');
    _farmNumber = TextEditingController(text: site?.farmNumber ?? '');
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
    for (final controller in [_name, _farmNumber, _area, _address, _latitude, _longitude, _notes, _photoPath]) {
      controller.addListener(() => _dirty = true);
    }
  }

  @override
  void dispose() {
    _name.dispose(); _farmNumber.dispose(); _area.dispose(); _address.dispose(); _latitude.dispose();
    _longitude.dispose(); _notes.dispose(); _photoPath.dispose();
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

  Future<void> _pickCoverImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (image == null) return;

      final appDirectory = await getApplicationDocumentsDirectory();
      final coverDirectory = Directory('${appDirectory.path}/farm_covers');
      await coverDirectory.create(recursive: true);
      final extension = image.path.contains('.')
          ? image.path.substring(image.path.lastIndexOf('.'))
          : '.jpg';
      final localFile = File(
        '${coverDirectory.path}/farm_cover_${DateTime.now().microsecondsSinceEpoch}$extension',
      );
      // XFile.saveTo supports Android Photo Picker content URIs as well as
      // regular cache-file paths. File(image.path).copy can fail on devices
      // where the picker returns a content:// URI.
      await image.saveTo(localFile.path);

      if (mounted) {
        setState(() {
          _photoPath.text = localFile.path;
          _dirty = true;
        });
      }
    } catch (error) {
      if (mounted) Get.snackbar('site_cover'.tr, error.toString());
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_isGettingLocation) return;
    setState(() => _isGettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw StateError('Location services are disabled.');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw StateError('Location permission was not granted.');
      }
      final position = await Geolocator.getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isEmpty) throw StateError('Could not resolve the current address.');
      final place = placemarks.first;
      final parts = [place.name, place.street, place.subLocality, place.locality,
        place.subAdministrativeArea, place.administrativeArea, place.postalCode, place.country]
        .whereType<String>().map((v) => v.trim()).where((v) => v.isNotEmpty).toSet();
      _address.text = parts.join(', ');
      _latitude.text = position.latitude.toString();
      _longitude.text = position.longitude.toString();
      _dirty = true;
    } catch (error) {
      if (mounted) Get.snackbar('location_error'.tr, error.toString());
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() {});
      return;
    }
    final draft = SiteDraft(
      name: _name.text.trim(),
      farmNumber: _farmNumber.text.trim().isEmpty ? null : _farmNumber.text.trim(),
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
    return Scaffold(
      appBar: AppBar(
        title: Text((_isEdit ? 'edit_site' : 'add_site').tr),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _cancel),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              width: double.infinity,
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_photoPath.text.isNotEmpty && File(_photoPath.text).existsSync())
                    Image.file(File(_photoPath.text), fit: BoxFit.cover)
                  else
                    const CustomPaint(painter: _FarmCoverPlaceholderPainter()),
                  Positioned(
                    right: 14,
                    bottom: 14,
                    child: Material(
                      color: Theme.of(context).colorScheme.surface,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: IconButton(
                        tooltip: 'add_cover_photo'.tr,
                        onPressed: _pickCoverImage,
                        icon: const Icon(Icons.add_a_photo_outlined),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(USizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
            Text('site_information'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: USizes.sm),
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              UTextField(
                controller: _name, labelText: 'farm_name'.tr, hintText: 'farm_name_hint'.tr,
                required: true, textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty ? 'site_name_required'.tr : null,
              ),
              const SizedBox(height: USizes.sm),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: UTextField(
                  controller: _farmNumber, labelText: 'farm_number'.tr, hintText: 'farm_number_hint'.tr,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                )),
                const SizedBox(width: USizes.sm),
                Expanded(child: UOptionField<String>(
                options: _farmTypeOptions.map((type) => UOption<String>(value: type, label: type.tr)).toList(),
                selectedValues: _farmTypes.toList(), labelText: 'farm_type'.tr,
                hintText: 'select_farm_types'.tr, required: true, multiOption: true, searchable: true,
                onMultiChanged: (values) => setState(() { _farmTypes..clear()..addAll(values); _dirty = true; }),
                validator: (_) => _farmTypes.isNotEmpty ? null : 'farm_type_required'.tr,
                )),
              ]),
            ]),
            const SizedBox(height: USizes.md),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: UTextField(
                controller: _area, labelText: 'site_area'.tr, required: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                validator: (value) { final area = double.tryParse(value ?? ''); return area == null || area <= 0 ? 'site_area_required'.tr : null; },
              )),
              const SizedBox(width: USizes.sm),
              Expanded(child: UOptionField<String>(
                options: _areaUnits.map((unit) => UOption<String>(value: unit, label: unit)).toList(),
                value: _areaUnit, labelText: 'area_unit'.tr, hintText: 'select_area_unit'.tr, required: true,
                onChanged: (value) => setState(() { _areaUnit = value; _dirty = true; }),
                validator: (value) => value == null ? 'area_unit_required'.tr : null,
              )),
              const SizedBox(width: USizes.sm),
              Expanded(child: UOptionField<String>(
                options: [
                  UOption<String>(value: 'Owned', label: 'owned'.tr),
                  UOption<String>(value: 'Leased', label: 'leased'.tr),
                  UOption<String>(value: 'Shared', label: 'shared'.tr),
                ],
                value: _ownership, labelText: 'ownership'.tr, hintText: 'select_ownership'.tr, required: true,
                onChanged: (value) => setState(() { _ownership = value; _dirty = true; }),
                validator: (value) => value == null ? 'ownership_required'.tr : null,
              )),
            ]),
            const SizedBox(height: USizes.lg),
            UTextField(
              controller: _address, labelText: 'address'.tr, hintText: 'site_address_hint'.tr,
              maxLines: 1,
              suffixIcon: IconButton(
                tooltip: 'use_current_location'.tr,
                onPressed: _isGettingLocation ? null : _useCurrentLocation,
                icon: _isGettingLocation
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location_rounded),
              ),
            ),
            const SizedBox(height: USizes.md),
            UTextField(controller: _notes, labelText: 'notes'.tr, hintText: 'notes'.tr, maxLines: 1),
            const SizedBox(height: USizes.xl),
            Row(children: [
              Expanded(child: UButton(text: 'cancel'.tr, style: UButtonStyle.outline, onPressed: _cancel)),
              const SizedBox(width: USizes.sm),
              Expanded(child: Obx(() {
                final controller = Get.find<SitesController>();
                return UButton(
                  text: controller.isSaving.value ? 'saving'.tr : (_isEdit ? 'update'.tr : 'save'.tr),
                  isLoading: controller.isSaving.value,
                  onPressed: controller.isSaving.value ? null : _submit,
                );
              })),
                ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmCoverPlaceholderPainter extends CustomPainter {
  const _FarmCoverPlaceholderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB9DCEB), Color(0xFFE5F0D8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sun = Paint()..color = const Color(0xFFFFD477);
    canvas.drawCircle(Offset(size.width * .82, size.height * .22), 25, sun);

    final hillPaint = Paint()..color = const Color(0xFF83AD68);
    final hill = Path()
      ..moveTo(0, size.height * .58)
      ..quadraticBezierTo(size.width * .28, size.height * .24, size.width * .52, size.height * .57)
      ..quadraticBezierTo(size.width * .78, size.height * .30, size.width, size.height * .52)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, hillPaint);

    final fieldPaint = Paint()..color = const Color(0xFF4F874A);
    final field = Path()
      ..moveTo(0, size.height * .78)
      ..quadraticBezierTo(size.width * .5, size.height * .53, size.width, size.height * .73)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(field, fieldPaint);

    final rows = Paint()
      ..color = const Color(0xFFB5CF83)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (.79 + i * .035);
      canvas.drawLine(
        Offset(size.width * .5, size.height * .66),
        Offset(size.width * (.08 + i * .14), y),
        rows,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}))],
                validator: (value) { final area = double.tryParse(value ?? ''); return area == null || area <= 0 ? 'site_area_required'.tr : null; },
              )),
              const SizedBox(width: USizes.sm),
              Expanded(child: UOptionField<String>(
                options: _areaUnits.map((unit) => UOption<String>(value: unit, label: unit)).toList(),
                value: _areaUnit, labelText: 'area_unit'.tr, hintText: 'select_area_unit'.tr, required: true,
                onChanged: (value) => setState(() { _areaUnit = value; _dirty = true; }),
                validator: (value) => value == null ? 'area_unit_required'.tr : null,
              )),
              const SizedBox(width: USizes.sm),
              Expanded(child: UOptionField<String>(
                options: [
                  UOption<String>(value: 'Owned', label: 'owned'.tr),
                  UOption<String>(value: 'Leased', label: 'leased'.tr),
                  UOption<String>(value: 'Shared', label: 'shared'.tr),
                ],
                value: _ownership, labelText: 'ownership'.tr, hintText: 'select_ownership'.tr, required: true,
                onChanged: (value) => setState(() { _ownership = value; _dirty = true; }),
                validator: (value) => value == null ? 'ownership_required'.tr : null,
              )),
            ]),
            const SizedBox(height: USizes.lg),
            UTextField(
              controller: _address, labelText: 'address'.tr, hintText: 'site_address_hint'.tr,
              maxLines: 1,
              suffixIcon: IconButton(
                tooltip: 'use_current_location'.tr,
                onPressed: _isGettingLocation ? null : _useCurrentLocation,
                icon: _isGettingLocation
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location_rounded),
              ),
            ),
            const SizedBox(height: USizes.md),
            UTextField(controller: _notes, labelText: 'notes'.tr, hintText: 'notes'.tr, maxLines: 1),
            const SizedBox(height: USizes.xl),
            Row(children: [
              Expanded(child: UButton(text: 'cancel'.tr, style: UButtonStyle.outline, onPressed: _cancel)),
              const SizedBox(width: USizes.sm),
              Expanded(child: Obx(() {
                final controller = Get.find<SitesController>();
                return UButton(
                  text: controller.isSaving.value ? 'saving'.tr : (_isEdit ? 'update'.tr : 'save'.tr),
                  isLoading: controller.isSaving.value,
                  onPressed: controller.isSaving.value ? null : _submit,
                );
              })),
                ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmCoverPlaceholderPainter extends CustomPainter {
  const _FarmCoverPlaceholderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB9DCEB), Color(0xFFE5F0D8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final sun = Paint()..color = const Color(0xFFFFD477);
    canvas.drawCircle(Offset(size.width * .82, size.height * .22), 25, sun);

    final hillPaint = Paint()..color = const Color(0xFF83AD68);
    final hill = Path()
      ..moveTo(0, size.height * .58)
      ..quadraticBezierTo(size.width * .28, size.height * .24, size.width * .52, size.height * .57)
      ..quadraticBezierTo(size.width * .78, size.height * .30, size.width, size.height * .52)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, hillPaint);

    final fieldPaint = Paint()..color = const Color(0xFF4F874A);
    final field = Path()
      ..moveTo(0, size.height * .78)
      ..quadraticBezierTo(size.width * .5, size.height * .53, size.width, size.height * .73)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(field, fieldPaint);

    final rows = Paint()
      ..color = const Color(0xFFB5CF83)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (.79 + i * .035);
      canvas.drawLine(
        Offset(size.width * .5, size.height * .66),
        Offset(size.width * (.08 + i * .14), y),
        rows,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
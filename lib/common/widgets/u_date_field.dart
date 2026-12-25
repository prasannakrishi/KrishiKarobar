import 'package:flutter/material.dart';

import '../../utils/helper/nepali_date_time.dart';
import 'u_display_size.dart';
import 'u_text_field.dart';

class UDateField extends StatefulWidget {
  const UDateField({
    super.key,
    this.controller,
    this.selectedDate,
    this.labelText = 'Date',
    this.hintText = 'Select Date',
    this.required = false,
    this.enabled = true,
    this.allowClear = true,
    this.firstDate,
    this.lastDate,
    this.onDateSelected,
    this.validator,
    this.displaySize,
  });

  final TextEditingController? controller;
  final DateTime? selectedDate;
  final String? labelText;
  final String hintText;
  final bool required;
  final bool enabled;
  final bool allowClear;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime?>? onDateSelected;
  final String? Function(String?)? validator;
  final UDisplaySize? displaySize;

  @override
  State<UDateField> createState() => _UDateFieldState();
}

class _UDateFieldState extends State<UDateField> {
  late TextEditingController _controller;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _date = widget.selectedDate;
    if (_date != null) _syncText();
  }

  @override
  void didUpdateWidget(covariant UDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controllerChanged = oldWidget.controller != widget.controller;
    final dateChanged = widget.selectedDate != oldWidget.selectedDate;

    if (controllerChanged) {
      if (oldWidget.controller == null) _controller.dispose();
      _controller = widget.controller ?? TextEditingController();
    }
    if (dateChanged) _date = widget.selectedDate;
    if (dateChanged || (controllerChanged && _date != null)) {
      if (_date == null) {
        _controller.clear();
      } else {
        _syncText();
      }
    }
  }

  void _syncText() {
    _controller.text = formatNepaliDate(_date!);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    if (!widget.enabled) return;
    final picked = await pickNepaliDate(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: widget.firstDate ?? DateTime(2020),
      lastDate: widget.lastDate ?? DateTime(2050),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _date = picked;
      _syncText();
    });
    widget.onDateSelected?.call(picked);
  }

  void _clearDate() {
    setState(() {
      _date = null;
      _controller.clear();
    });
    widget.onDateSelected?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    return UTextField(
      controller: _controller,
      labelText: widget.labelText,
      hintText: widget.hintText,
      required: widget.required,
      readOnly: true,
      enabled: widget.enabled,
      validator: widget.validator,
      onTap: _pickDate,
      displaySize: widget.displaySize,
      prefixIcon: const Icon(Icons.calendar_month_rounded, size: 20),
      suffixIcon: widget.allowClear && _date != null
          ? IconButton(
              tooltip: 'Clear date',
              onPressed: widget.enabled ? _clearDate : null,
              icon: const Icon(Icons.close_rounded),
            )
          : null,
    );
  }
}

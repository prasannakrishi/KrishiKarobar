import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'u_display_size.dart';

class UFilterChip extends StatelessWidget {
  const UFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    this.displaySize,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final int? count;
  final UDisplaySize? displaySize;

  @override
  Widget build(BuildContext context) {
    if (displaySize case final size?) return _build(context, size);
    return Obx(
      () => _build(
        context,
        UDisplaySizeController.instance.displaySize.value,
      ),
    );
  }

  Widget _build(BuildContext context, UDisplaySize size) {
    final scheme = Theme.of(context).colorScheme;
    final text = count == null ? label : '$label ($count)';
    return ChoiceChip(
      label: Text(
        text,
        style: TextStyle(
          fontSize: size.labelSize,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerLow,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size.borderRadius + 8),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: size.spacing / 2,
        vertical: size.spacing / 4,
      ),
    );
  }
}

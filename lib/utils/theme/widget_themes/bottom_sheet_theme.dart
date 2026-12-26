import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class UBottomSheetTheme {
  UBottomSheetTheme._();

  static final lightBottomSheetTheme = BottomSheetThemeData(
    showDragHandle: true,
    dragHandleColor: UColors.darkGrey.withValues(alpha: 0.35),
    backgroundColor: UColors.lightSurface.withValues(alpha: 0.98),
    modalBackgroundColor: UColors.lightSurface.withValues(alpha: 0.98),
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  );

  static final darkBottomSheetTheme = BottomSheetThemeData(
    showDragHandle: true,
    dragHandleColor: UColors.grey.withValues(alpha: 0.35),
    backgroundColor: UColors.darkSurface.withValues(alpha: 0.98),
    modalBackgroundColor: UColors.darkSurface.withValues(alpha: 0.98),
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  );
}

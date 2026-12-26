import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class UElevatedButtonTheme {
  UElevatedButtonTheme._();

  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: UColors.primary,
      foregroundColor: UColors.white,
      disabledBackgroundColor: UColors.grey,
      disabledForegroundColor: UColors.darkGrey,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      minimumSize: const Size(0, 48),
      textStyle: const TextStyle(
        fontSize: USizes.fontSizeMd,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(USizes.buttonRadius + 4),
      ),
    ),
  );

  static final darkElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: UColors.primary,
      foregroundColor: UColors.white,
      disabledBackgroundColor: UColors.darkerGrey,
      disabledForegroundColor: UColors.grey,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      minimumSize: const Size(0, 48),
      textStyle: const TextStyle(
        fontSize: USizes.fontSizeMd,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(USizes.buttonRadius + 4),
      ),
    ),
  );
}

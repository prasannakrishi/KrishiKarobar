import 'package:flutter/material.dart';

import '../../utils/constants/colors.dart';

class UShadowStyle {
  UShadowStyle._();

  static final verticalProductShadow = BoxShadow(
    color: UColors.darkGrey.withValues(alpha: 0.12),
    blurRadius: 24,
    spreadRadius: 0,
    offset: const Offset(0, 8),
  );

  static final horizontalProductShadow = BoxShadow(
    color: UColors.darkGrey.withValues(alpha: 0.10),
    blurRadius: 20,
    spreadRadius: 0,
    offset: const Offset(6, 0),
  );
}

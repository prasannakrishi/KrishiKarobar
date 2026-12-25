import 'package:flutter/material.dart';

import 'u_loading.dart';

class UCircularLoader extends StatelessWidget {
  const UCircularLoader({
    super.key,
    this.size = 36,
    this.color,
    this.message,
  });

  final double size;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return ULoading(size: size, color: color, message: message);
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum _SnackbarKind { success, error, warning, info }

class USnackbar {
  USnackbar._();

  static void success({
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 3),
  }) => _show(_SnackbarKind.success, title, message, duration);

  static void error({
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 4),
  }) => _show(_SnackbarKind.error, title, message, duration);

  static void warning({
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 3),
  }) => _show(_SnackbarKind.warning, title, message, duration);

  static void info({
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 3),
  }) => _show(_SnackbarKind.info, title, message, duration);

  static void _show(
    _SnackbarKind kind,
    String title,
    String? message,
    Duration duration,
  ) {
    final scheme = Get.theme.colorScheme;
    final (background, foreground, icon) = switch (kind) {
      _SnackbarKind.success => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.check_circle_rounded,
        ),
      _SnackbarKind.error => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.error_rounded,
        ),
      _SnackbarKind.warning => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
          Icons.warning_rounded,
        ),
      _SnackbarKind.info => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
          Icons.info_rounded,
        ),
    };

    Get.snackbar(
      title,
      message ?? '',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: background,
      colorText: foreground,
      icon: Icon(icon, color: foreground),
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 18,
      duration: duration,
      snackStyle: SnackStyle.FLOATING,
      titleText: Text(
        title,
        style: Get.theme.textTheme.titleSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
      messageText: message == null || message.isEmpty
          ? const SizedBox.shrink()
          : Text(
              message,
              style: Get.theme.textTheme.bodySmall?.copyWith(color: foreground),
            ),
    );
  }
}

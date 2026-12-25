import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'u_button.dart';
import 'u_display_size.dart';

class UDialog extends StatelessWidget {
  const UDialog({
    super.key,
    required this.title,
    required this.content,
    this.confirmText = 'OK',
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.isDanger = false,
    this.displaySize,
  });

  final String title;
  final Widget content;
  final String confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDanger;
  final UDisplaySize? displaySize;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    String confirmText = 'OK',
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDanger = false,
  }) {
    return showDialog<T>(
      context: context,
      builder: (context) => UDialog(
        title: title,
        content: content,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        isDanger: isDanger,
      ),
    );
  }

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
    final theme = Theme.of(context);
    return AlertDialog(
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size.borderRadius + 10),
      ),
      titlePadding: EdgeInsets.fromLTRB(
        size.spacing * 1.5,
        size.spacing * 1.5,
        size.spacing * 1.5,
        size.spacing / 2,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: size.spacing * 1.5),
      actionsPadding: EdgeInsets.all(size.spacing * 1.2),
      title: Text(title, style: theme.textTheme.titleLarge),
      content: SingleChildScrollView(child: content),
      actions: [
        if (cancelText != null)
          UButton(
            text: cancelText!,
            style: UButtonStyle.text,
            displaySize: size,
            onPressed: () {
              onCancel?.call();
              Navigator.of(context).pop();
            },
          ),
        UButton(
          text: confirmText,
          style: isDanger ? UButtonStyle.danger : UButtonStyle.primary,
          displaySize: size,
          onPressed: () {
            onConfirm?.call();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

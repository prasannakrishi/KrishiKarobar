import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'u_display_size.dart';

enum UButtonStyle { primary, secondary, outline, text, danger }

/// Theme-aware button used throughout the application.
class UButton extends StatelessWidget {
  const UButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.style = UButtonStyle.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.displaySize,
  });

  final String text;
  final VoidCallback? onPressed;
  final UButtonStyle style;
  final Widget? icon;
  final bool isLoading;
  final bool isFullWidth;
  final UDisplaySize? displaySize;

  @override
  Widget build(BuildContext context) {
    if (displaySize case final size?) {
      return _buildButton(context, size);
    }
    return Obx(
      () => _buildButton(
        context,
        UDisplaySizeController.instance.displaySize.value,
      ),
    );
  }

  Widget _buildButton(BuildContext context, UDisplaySize size) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = switch (style) {
      UButtonStyle.primary => scheme.onPrimary,
      UButtonStyle.danger => scheme.onError,
      UButtonStyle.secondary => scheme.onSecondaryContainer,
      UButtonStyle.outline || UButtonStyle.text => scheme.primary,
    };
    final background = switch (style) {
      UButtonStyle.primary => scheme.primary,
      UButtonStyle.secondary => scheme.secondaryContainer,
      UButtonStyle.danger => scheme.error,
      UButtonStyle.outline || UButtonStyle.text => Colors.transparent,
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: size.iconSize,
            height: size.iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: foreground,
            ),
          )
        else if (icon != null) ...[
          IconTheme(
            data: IconThemeData(size: size.iconSize, color: foreground),
            child: icon!,
          ),
          SizedBox(width: size.spacing / 2),
        ],
        if (!isLoading)
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: size.fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(size.borderRadius + 6),
    );
    final buttonStyle = ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(foreground),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? scheme.onSurface.withValues(alpha: 0.12)
            : background,
      ),
      overlayColor: WidgetStatePropertyAll(
        foreground.withValues(alpha: 0.08),
      ),
      elevation: WidgetStatePropertyAll(
        style == UButtonStyle.primary ? 1 : 0,
      ),
      padding: WidgetStatePropertyAll(size.buttonPadding),
      minimumSize: WidgetStatePropertyAll(Size(0, size.buttonHeight)),
      shape: WidgetStatePropertyAll(shape),
      side: WidgetStatePropertyAll(
        style == UButtonStyle.outline
            ? BorderSide(color: scheme.outline)
            : BorderSide.none,
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: size.fontSize, fontWeight: FontWeight.w600),
      ),
    );

    final VoidCallback? callback = isLoading ? null : onPressed;
    final Widget button = style == UButtonStyle.text
        ? TextButton(onPressed: callback, style: buttonStyle, child: content)
        : style == UButtonStyle.outline
            ? OutlinedButton(onPressed: callback, style: buttonStyle, child: content)
            : ElevatedButton(onPressed: callback, style: buttonStyle, child: content);

    return isFullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

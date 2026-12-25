import 'package:flutter/material.dart';

enum UPopupPresentation {
  centerDialog,
  bottomSheet,
  expandableBottomSheet,
}

/// Shared popup surface for compact dialogs and bottom-up form workflows.
class UPopupForm {
  UPopupForm._();

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget child,
    Widget? actions,
    UPopupPresentation presentation = UPopupPresentation.bottomSheet,
    bool isDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    double initialHeightFactor = 0.72,
    double maxHeightFactor = 0.94,
  }) {
    if (presentation == UPopupPresentation.centerDialog) {
      return showDialog<T>(
        context: context,
        barrierDismissible: isDismissible,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.65,
            ),
            child: SingleChildScrollView(child: child),
          ),
          actions: actions == null ? null : [actions],
        ),
      );
    }

    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxHeight = screenHeight * maxHeightFactor;
    final initialHeight = screenHeight * initialHeightFactor;
    final expandable =
        presentation == UPopupPresentation.expandableBottomSheet;

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      constraints: BoxConstraints(maxHeight: maxHeight),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
        final availableHeight =
            (expandable ? maxHeight : initialHeight) - bottomInset;

        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: expandable
              ? DraggableScrollableSheet(
                  expand: false,
                  initialChildSize:
                      (initialHeight / maxHeight).clamp(0.35, 1.0).toDouble(),
                  minChildSize: 0.35,
                  maxChildSize: 1,
                  builder: (context, scrollController) => _sheetContent(
                    context,
                    title: title,
                    subtitle: subtitle,
                    child: child,
                    actions: actions,
                    scrollController: scrollController,
                  ),
                )
              : SizedBox(
                  height: availableHeight.clamp(0.0, maxHeight).toDouble(),
                  child: _sheetContent(
                    sheetContext,
                    title: title,
                    subtitle: subtitle,
                    child: child,
                    actions: actions,
                  ),
                ),
        );
      },
    );
  }

  static Widget _sheetContent(
    BuildContext context, {
    required String title,
    required String? subtitle,
    required Widget child,
    required Widget? actions,
    ScrollController? scrollController,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: child,
          ),
        ),
        if (actions != null) ...[
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: actions,
            ),
          ),
        ],
      ],
    );
  }
}

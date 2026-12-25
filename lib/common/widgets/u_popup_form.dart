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
    switch (presentation) {
      case UPopupPresentation.centerDialog:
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
      case UPopupPresentation.bottomSheet:
      case UPopupPresentation.expandableBottomSheet:
        final expandable =
            presentation == UPopupPresentation.expandableBottomSheet;
        final screenHeight = MediaQuery.sizeOf(context).height;
        final maxHeight = screenHeight * maxHeightFactor;
        final initialHeight = screenHeight * initialHeightFactor;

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
              child: SizedBox(
                height: availableHeight.clamp(0.0, maxHeight).toDouble(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(sheetContext).textTheme.titleLarge,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: Theme.of(sheetContext).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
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
                ),
              ),
            );
          },
        );
    }
  }
}

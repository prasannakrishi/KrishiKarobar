import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'package:krishikarobar/utils/constants/sizes.dart';

/// Reusable app bar for UPage.
///
/// Provides a consistent app bar with configurable title, subtitle,
/// leading widget (back arrow or custom icon), and actions.
class UPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UPageAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leadingIcon,
    this.showBackArrow = false,
    this.actions,
    this.leadingOnPressed,
    this.tooltip,
    this.toolbarHeight,
  });

  /// Title text
  final String? title;

  /// Subtitle text shown below title
  final String? subtitle;

  /// Leading icon data (back arrow if showBackArrow is false, otherwise ignored)
  final IconData? leadingIcon;

  /// Whether to show a back arrow button
  final bool showBackArrow;

  /// Action widgets in the app bar
  final List<Widget>? actions;

  /// Callback when leading widget is pressed
  final VoidCallback? leadingOnPressed;

  /// Tooltip for the back button
  final String? tooltip;

  /// Custom toolbar height (defaults to 56.0)
  final double? toolbarHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final double height = toolbarHeight ?? USizes.appBarHeight;

    return AppBar(
      toolbarHeight: height,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 8,
      leading: showBackArrow
          ? IconButton(
              tooltip:
                  tooltip ??
                  MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: leadingOnPressed ?? () => Get.back(),
              icon: const Icon(Iconsax.arrow_left),
            )
          : leadingIcon != null
          ? IconButton(
              onPressed: leadingOnPressed,
              icon: Icon(leadingIcon),
              tooltip: tooltip,
            )
          : null,
      title: _buildTitle(theme),
      actions: actions,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  Widget _buildTitle(ThemeData theme) {
    final textStyle = theme.textTheme.titleLarge ?? const TextStyle();

    if (subtitle != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title ?? '',
            style: textStyle.copyWith(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: textStyle.copyWith(
              fontSize: textStyle.fontSize! * 0.8,
              fontWeight: FontWeight.w400,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      );
    }

    return Text(
      title ?? '',
      style: textStyle,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  @override
  Size get preferredSize =>
      Size(double.infinity, toolbarHeight ?? USizes.appBarHeight);
}

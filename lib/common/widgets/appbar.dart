import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../utils/constants/sizes.dart';

/// Shared Material 3 app bar with a restrained iOS-inspired title hierarchy.
class UAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.showBackArrow = false,
    this.showUserName = true,
    this.leadingIcon,
    this.actions,
    this.leadingOnPressed,
  });

  final String? title;
  final Widget? titleWidget;
  final bool showBackArrow;
  final bool showUserName;
  final IconData? leadingIcon;
  final List<Widget>? actions;
  final VoidCallback? leadingOnPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppBar(
      toolbarHeight: USizes.appBarHeight,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 8,
      leading: showBackArrow
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: leadingOnPressed ?? () => Get.back(),
              icon: const Icon(Iconsax.arrow_left),
            )
          : leadingIcon != null
              ? IconButton(
                  onPressed: leadingOnPressed,
                  icon: Icon(leadingIcon),
                )
              : null,
      title: DefaultTextStyle(
        style: theme.textTheme.titleLarge ?? const TextStyle(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: titleWidget ?? Text(title ?? ''),
      ),
      actions: actions,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(USizes.appBarHeight);
}

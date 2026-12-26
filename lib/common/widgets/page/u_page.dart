import 'package:flutter/material.dart';

import 'package:krishikarobar/common/common.dart';
import 'package:krishikarobar/utils/constants/sizes.dart';

/// Standard reusable page template for KrishiKarobar.
///
/// Provides consistent Scaffold integration, AppBar, background, padding,
/// safe area, scrollable content options, and page state management.
///
/// Usage example:
/// ```dart
/// UPage(
///   appBar: UAppBar(title: 'My Page'),
///   body: const MyContent(),
/// )
/// ```
class UPage extends StatelessWidget {
  const UPage({
    super.key,
    this.appBar,
    this.appBarHeight,
    this.showAppBar = true,
    this.title,
    this.subtitle,
    this.leading,
    this.leadingWidth,
    this.actions,
    this.backgroundColor,
    this.extendBody = false,
    this.safeArea = true,
    this.keyboardPadding = true,
    this.scrollable = true,
    this.floatingActionButton,
    this.bottomAction,
    this.bottomContentPadding,
    this.pageState = PageState.normal,
    this.onRefresh,
    this.refreshTitle,
    this.customBody,
    this.responsive,
  });

  /// Optional app bar widget
  final PreferredSizeWidget? appBar;

  /// Custom app bar height (defaults to 56.0)
  final double? appBarHeight;

  /// Whether to show the app bar (default: true)
  final bool showAppBar;

  /// Title text for auto-generated app bar
  final String? title;

  /// Subtitle text shown below title in app bar
  final String? subtitle;

  /// Leading widget (back button, icon, etc.)
  final Widget? leading;

  /// Width for leading widget
  final double? leadingWidth;

  /// Action widgets in app bar
  final List<Widget>? actions;

  /// Background color for the page
  final Color? backgroundColor;

  /// Whether to extend body behind app bar
  final bool extendBody;

  /// Whether to wrap body in SafeArea
  final bool safeArea;

  /// Whether to add keyboard padding (adjusts for soft keyboard)
  final bool keyboardPadding;

  /// Whether content should be scrollable (default: true)
  final bool scrollable;

  /// Floating action button
  final Widget? floatingActionButton;

  /// Bottom action area (persistent button/action at bottom)
  final Widget? bottomAction;

  /// Padding for bottom content area
  final EdgeInsets? bottomContentPadding;

  /// Page state controlling what content is shown
  final PageState pageState;

  /// Refresh callback for refresh indicator
  final VoidCallback? onRefresh;

  /// Title for refresh indicator
  final String? refreshTitle;

  /// Custom body content (overrides default content based on pageState)
  final Widget? customBody;

  /// Whether to use responsive layout adaptations
  final bool? responsive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double padding = USizes.md;

    // Determine effective page state
    final effectiveState = pageState;

    // Build the body based on page state if no custom body provided
    Widget bodyContent =
        customBody ?? _buildStateContent(context, effectiveState, theme);

    // Determine the top padding based on app bar
    final double topPadding = showAppBar
        ? (appBarHeight ?? USizes.appBarHeight) + USizes.sm
        : USizes.sm;

    // Determine bottom padding
    final double bottomPadding = bottomContentPadding?.bottom ?? padding;

    // Wrap in SafeArea if configured
    Widget content = safeArea
        ? SafeArea(
            top: showAppBar,
            bottom: floatingActionButton != null,
            child: bodyContent,
          )
        : bodyContent;

    // Determine if content should be scrollable
    Widget contentWidget = scrollable
        ? SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              top: topPadding,
              left: padding,
              right: padding,
              bottom: bottomPadding,
            ),
            child: content,
          )
        : Padding(
            padding: EdgeInsets.only(
              top: topPadding,
              left: padding,
              right: padding,
              bottom: bottomPadding,
            ),
            child: content,
          );

    // Wrap in scaffold with background
    return UAppScaffold(
      key: key,
      transparentBackground: false,
      body: contentWidget,
      extendBodyBehindAppBar: extendBody,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomAction != null
          ? bottomAction
          : bottomContentPadding != null
          ? Container(
              padding: bottomContentPadding!,
              child: const SizedBox.shrink(),
            )
          : null,
    );
  }

  /// Build content based on page state
  Widget _buildStateContent(
    BuildContext context,
    PageState state,
    ThemeData theme,
  ) {
    switch (state) {
      case PageState.loading:
        return const ULoading();
      case PageState.empty:
        return const UEmptyState(
          title: 'No data available',
          message: 'There is no content to display.',
          icon: Icons.folder_open_rounded,
        );
      case PageState.error:
        return UEmptyState(
          title: 'Error',
          message: 'Something went wrong. Please try again.',
          icon: Icons.error_outline_rounded,
          actionLabel: 'Retry',
          onAction: () {},
        );
      case PageState.accessDenied:
        return const AccessDeniedScreen(title: 'Access unavailable');
      case PageState.normal:
        return const SizedBox.shrink();
    }
  }
}

/// Information about the current UPage state
class UPageStateInfo {
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomAction;
  final bool showAppBar;
  final bool scrollable;
  final PageState pageState;
  final VoidCallback? onRefresh;
  final String? refreshTitle;
  final Widget? customBody;
  final bool safeArea;
  final bool keyboardPadding;
  final bool extendBody;
  final Color? backgroundColor;
  final double? appBarHeight;
  final EdgeInsets? bottomContentPadding;
  final bool responsive;

  UPageStateInfo({
    this.appBar,
    this.floatingActionButton,
    this.bottomAction,
    this.showAppBar = true,
    this.scrollable = true,
    this.pageState = PageState.normal,
    this.onRefresh,
    this.refreshTitle,
    this.customBody,
    this.safeArea = true,
    this.keyboardPadding = true,
    this.extendBody = false,
    this.backgroundColor,
    this.appBarHeight,
    this.bottomContentPadding,
    this.responsive = false,
  });
}

/// Page state types for controlling content display
enum PageState {
  /// Normal content state
  normal,

  /// Loading state showing a progress indicator
  loading,

  /// Empty state showing no content message
  empty,

  /// Error state showing error message with retry option
  error,

  /// Access denied state
  accessDenied,
}

/// Convenience widget that provides a complete page with common setup
///
/// This is a shortcut for creating a standard UPage with minimal configuration.
class UPageBuilder extends StatelessWidget {
  const UPageBuilder({
    super.key,
    required this.child,
    this.appBarTitle,
    this.appBarSubtitle,
    this.showAppBar = true,
    this.pageState = PageState.normal,
    this.onRefresh,
    this.refreshTitle,
    this.floatingActionButton,
    this.bottomAction,
  });

  final Widget child;
  final String? appBarTitle;
  final String? appBarSubtitle;
  final bool showAppBar;
  final PageState pageState;
  final VoidCallback? onRefresh;
  final String? refreshTitle;
  final Widget? floatingActionButton;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) => UPage(
    appBar: showAppBar
        ? UAppBar(
            title: appBarTitle,
            subtitle: appBarSubtitle,
            showBackArrow: appBarTitle != null,
          )
        : null,
    pageState: pageState,
    onRefresh: onRefresh,
    refreshTitle: refreshTitle,
    customBody: child,
    floatingActionButton: floatingActionButton,
    bottomAction: bottomAction,
  );

  @override
  Size get preferredSize =>
      Size(kToolbarHeight, kToolbarHeight + kBottomNavigationBarHeight + 80);
}

/// Helper method to add a refresh indicator to a UPage page
Widget refreshIndicator({
  required Widget child,
  required RefreshCallback onRefresh,
  String? refreshTitle,
}) {
  if (onRefresh == null) return child;

  return RefreshIndicator(onRefresh: onRefresh, child: child, displacement: 16);
}

import 'package:flutter/material.dart';

import 'package:krishikarobar/common/common.dart';
import 'package:krishikarobar/utils/constants/sizes.dart';

import 'u_page.dart'; // For PageState enum

/// A stateful widget that manages page state transitions
/// (loading, empty, error, access denied, normal) for UPage.
///
/// Usage:
/// ```dart
/// UPageStateHandler(
///   pageState: _pageState,
///   onLoading: () => _fetchData(),
///   onEmpty: () => _showEmptyState(),
///   onError: () => _handleError(),
///   child: MyContent(),
///   floatingActionButton: _fab,
///   bottomAction: _bottomBar,
/// )
class UPageStateHandler extends StatefulWidget {
  const UPageStateHandler({
    super.key,
    required this.child,
    required this.pageState,
    this.onLoading,
    this.onEmpty,
    this.onError,
    this.onAccessDenied,
    this.floatingActionButton,
    this.bottomAction,
    this.refreshTitle,
    this.refreshOnTap,
  });

  /// The child widget to display in normal state
  final Widget child;

  /// Current page state
  final PageState pageState;

  /// Callback when page should show loading state
  final VoidCallback? onLoading;

  /// Callback when page should show empty state
  final VoidCallback? onEmpty;

  /// Callback when page should show error state
  final VoidCallback? onError;

  /// Callback when page should show access denied state
  final VoidCallback? onAccessDenied;

  /// Optional floating action button
  final Widget? floatingActionButton;

  /// Optional bottom action bar
  final Widget? bottomAction;

  /// Title for refresh indicator
  final String? refreshTitle;

  /// Called when empty/error state is tapped (if refreshOnTap is true)
  final VoidCallback? refreshOnTap;

  @override
  State<UPageStateHandler> createState() => _UPageStateHandlerState();
}

class _UPageStateHandlerState extends State<UPageStateHandler> {
  late PageState _currentState;

  @override
  initState() {
    super.initState();
    _currentState = widget.pageState;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double padding = USizes.md;

    // Determine bottom padding
    final double bottomPadding = padding;

    // Build content based on current state
    Widget stateContent = _buildStateContent(_currentState, theme);

    // Wrap in SafeArea
    Widget safeAreaContent = SafeArea(
      top: true,
      bottom: false,
      child: stateContent,
    );

    // Add keyboard padding
    Widget keyboardContent = MediaQuery(
      data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero),
      child: safeAreaContent,
    );

    // Add scrolling container
    Widget scrollContent = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        top: USizes.sm,
        left: padding,
        right: padding,
        bottom: bottomPadding,
      ),
      child: keyboardContent,
    );

    // Add refresh indicator if callbacks are provided
    Widget refreshableContent =
        widget.onLoading != null ||
            widget.onEmpty != null ||
            widget.onError != null
        ? RefreshIndicator(
            onRefresh: () async {
              if (widget.onLoading != null) widget.onLoading!();
              if (widget.onError != null) widget.onError!();
              if (widget.onEmpty != null) widget.onEmpty!();
            },
            displacement: 16,
            child: scrollContent,
          )
        : scrollContent;

    return UAppScaffold(
      transparentBackground: false,
      body: refreshableContent,
      extendBodyBehindAppBar: false,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: widget.bottomAction,
    );
  }

  Widget _buildStateContent(PageState state, ThemeData theme) {
    switch (state) {
      case PageState.loading:
        return _buildLoadingContent(theme);
      case PageState.empty:
        return _buildEmptyContent(theme);
      case PageState.error:
        return _buildErrorContent(theme);
      case PageState.accessDenied:
        return const AccessDeniedScreen(title: 'Access unavailable');
      case PageState.normal:
        return widget.child;
    }
  }

  Widget _buildLoadingContent(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ULoading(
          size: 48,
          color: theme.colorScheme.primary,
          message: 'Loading data...',
        ),
      ),
    );
  }

  Widget _buildEmptyContent(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: UEmptyState(
          title: 'No data available',
          message: 'There is no content to display.',
          icon: Icons.folder_open_rounded,
          onAction: () {
            if (widget.refreshOnTap != null) {
              widget.refreshOnTap!();
            }
          },
        ),
      ),
    );
  }

  Widget _buildErrorContent(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: UEmptyState(
          title: 'Error',
          message: 'Something went wrong. Please try again.',
          icon: Icons.error_outline_rounded,
          actionLabel: 'Retry',
          onAction: () {
            if (widget.onError != null) {
              widget.onError!();
            }
          },
        ),
      ),
    );
  }
}

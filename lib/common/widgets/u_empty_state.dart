import 'package:flutter/material.dart';

import 'u_button.dart';

class UEmptyState extends StatelessWidget {
  const UEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.folder_open_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 76,
                height: 76,
                child: Icon(
                  icon,
                  size: 34,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              UButton(
                text: actionLabel!,
                onPressed: onAction,
                style: UButtonStyle.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

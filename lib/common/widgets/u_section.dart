import 'package:flutter/material.dart';

class USection extends StatelessWidget {
  const USection({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.onTrailingTap,
  });

  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              onTrailingTap == null
                  ? trailing!
                  : InkWell(
                      onTap: onTrailingTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: trailing!,
                      ),
                    ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

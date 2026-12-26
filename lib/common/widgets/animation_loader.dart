import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../utils/constants/sizes.dart';
import 'u_button.dart';

class UAnimationLoader extends StatelessWidget {
  const UAnimationLoader({
    super.key,
    required this.text,
    required this.animation,
    this.showAction = false,
    this.actionText,
    this.onActionPressed,
  });

  final String text;
  final String animation;
  final bool showAction;
  final String? actionText;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              animation,
              width: MediaQuery.sizeOf(context).width * 0.72,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: USizes.defaultSpace),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (showAction) ...[
              const SizedBox(height: 20),
              UButton(
                text: actionText ?? 'Try again',
                onPressed: onActionPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

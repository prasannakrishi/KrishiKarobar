import 'package:flutter/material.dart';

import 'app_scaffold.dart';
import 'appbar.dart';
import 'u_empty_state.dart';

/// Defensive UI for routes whose feature-level permission check fails.
class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return UAppScaffold(
      appBar: UAppBar(title: title, showBackArrow: true),
      body: const UEmptyState(
        title: 'Access unavailable',
        message: "You don't have permission to perform this action.",
        icon: Icons.lock_outline_rounded,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:message_suggester_app/suggestions/tokens/app_icons.dart';

/// Error banner displaying a user-friendly error message.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    required this.message,
    this.onDismiss,
    super.key,
  });

  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) => ShadCard(
    backgroundColor: Colors.red.shade50,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(AppIcons.circleAlert, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red),
            ),
          ),
          if (onDismiss != null)
            ShadIconButton(
              icon: const Icon(AppIcons.x, size: 16),
              onPressed: onDismiss,
            ),
        ],
      ),
    ),
  );
}

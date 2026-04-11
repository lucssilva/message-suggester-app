import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:message_suggester_app/suggestions/tokens/app_icons.dart';

/// A card displaying a single suggestion with copy and share actions.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    required this.text,
    this.onShare,
    super.key,
  });

  final String text;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) => ShadCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          const SizedBox(width: 8),
          ShadIconButton(
            icon: const Icon(AppIcons.copy, size: 18),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
            },
          ),
          const SizedBox(width: 4),
          ShadIconButton(
            icon: const Icon(AppIcons.share, size: 18),
            onPressed: onShare,
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import 'package:message_suggester_app/suggestions/components/suggestion_card.dart';

/// Renders a list of [SuggestionCard] widgets.
class SuggestionList extends StatelessWidget {
  const SuggestionList({
    required this.suggestions,
    this.onShare,
    super.key,
  });

  final List<String> suggestions;
  final void Function(int index)? onShare;

  @override
  Widget build(BuildContext context) => ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: suggestions.length,
    itemBuilder: (context, index) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SuggestionCard(
        text: suggestions[index],
        onShare: onShare != null ? () => onShare!(index) : null,
      ),
    ),
  );
}

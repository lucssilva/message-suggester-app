import 'package:flutter/material.dart';

import 'package:message_suggester_app/suggestions/components/occasion_select.dart';
import 'package:message_suggester_app/suggestions/components/relationship_select.dart';
import 'package:message_suggester_app/suggestions/elements/app_button.dart';

/// Form composing occasion + relationship selects and submit button.
class SuggestionForm extends StatefulWidget {
  const SuggestionForm({
    required this.onSubmit,
    this.isLoading = false,
    super.key,
  });

  final void Function(String occasion, String relationship) onSubmit;
  final bool isLoading;

  @override
  State<SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends State<SuggestionForm> {
  String _occasion = '';
  String _relationship = '';

  bool get _isValid => _occasion.isNotEmpty && _relationship.isNotEmpty;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OccasionSelect(
        onChanged: (value) => setState(() => _occasion = value),
      ),
      const SizedBox(height: 16),
      RelationshipSelect(
        onChanged: (value) => setState(() => _relationship = value),
      ),
      const SizedBox(height: 24),
      AppButton(
        label: 'Get Suggestions',
        onPressed: _isValid
            ? () => widget.onSubmit(_occasion, _relationship)
            : () {},
        isLoading: widget.isLoading,
      ),
    ],
  );
}

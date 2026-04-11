import 'package:flutter/material.dart';

import 'package:message_suggester_app/suggestions/elements/app_input.dart';
import 'package:message_suggester_app/suggestions/elements/app_select.dart';

/// Preset relationships for the suggestion form.
enum RelationshipPreset {
  friend('Friend'),
  family('Family'),
  partner('Partner'),
  colleague('Colleague'),
  other('Other');

  const RelationshipPreset(this.label);
  final String label;
}

/// Relationship selector with presets and "Other" free-text.
class RelationshipSelect extends StatefulWidget {
  const RelationshipSelect({
    required this.onChanged,
    super.key,
  });

  final ValueChanged<String> onChanged;

  @override
  State<RelationshipSelect> createState() => _RelationshipSelectState();
}

class _RelationshipSelectState extends State<RelationshipSelect> {
  RelationshipPreset? _selected;
  String _customValue = '';

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppSelect(
        key: const Key('relationshipSelect'),
        placeholder: 'Select relationship',
        items: RelationshipPreset.values
            .map((r) => SelectItem(value: r.name, label: r.label))
            .toList(),
        onChanged: (value) {
          final preset = RelationshipPreset.values.firstWhere(
            (r) => r.name == value,
          );
          setState(() => _selected = preset);
          if (preset != RelationshipPreset.other) {
            widget.onChanged(preset.label);
          } else {
            widget.onChanged(_customValue);
          }
        },
      ),
      if (_selected == RelationshipPreset.other) ...[
        const SizedBox(height: 8),
        AppInput(
          placeholder: 'Enter relationship',
          onChanged: (value) {
            _customValue = value;
            widget.onChanged(value);
          },
        ),
      ],
    ],
  );
}

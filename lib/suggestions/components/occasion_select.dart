import 'package:flutter/material.dart';

import 'package:message_suggester_app/suggestions/elements/app_input.dart';
import 'package:message_suggester_app/suggestions/elements/app_select.dart';

/// Preset occasions for the suggestion form.
enum OccasionPreset {
  birthday('Birthday'),
  anniversary('Anniversary'),
  wedding('Wedding'),
  graduation('Graduation'),
  thankYou('Thank You'),
  other('Other');

  const OccasionPreset(this.label);
  final String label;
}

/// Occasion selector with presets and "Other" free-text.
class OccasionSelect extends StatefulWidget {
  const OccasionSelect({
    required this.onChanged,
    super.key,
  });

  final ValueChanged<String> onChanged;

  @override
  State<OccasionSelect> createState() => _OccasionSelectState();
}

class _OccasionSelectState extends State<OccasionSelect> {
  OccasionPreset? _selected;
  String _customValue = '';

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppSelect(
        key: const Key('occasionSelect'),
        placeholder: 'Select occasion',
        items: OccasionPreset.values
            .map((o) => SelectItem(value: o.name, label: o.label))
            .toList(),
        onChanged: (value) {
          final preset = OccasionPreset.values.firstWhere(
            (o) => o.name == value,
          );
          setState(() => _selected = preset);
          if (preset != OccasionPreset.other) {
            widget.onChanged(preset.label);
          } else {
            widget.onChanged(_customValue);
          }
        },
      ),
      if (_selected == OccasionPreset.other) ...[
        const SizedBox(height: 8),
        AppInput(
          placeholder: 'Enter occasion',
          onChanged: (value) {
            _customValue = value;
            widget.onChanged(value);
          },
        ),
      ],
    ],
  );
}

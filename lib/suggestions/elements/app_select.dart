import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A dropdown select wrapping [ShadSelect].
class AppSelect extends StatelessWidget {
  const AppSelect({
    required this.placeholder,
    required this.items,
    required this.onChanged,
    this.selectedValue,
    super.key,
  });

  final String placeholder;
  final List<SelectItem> items;
  final ValueChanged<String> onChanged;
  final String? selectedValue;

  @override
  Widget build(BuildContext context) => ShadSelect<String>(
    placeholder: Text(placeholder),
    initialValue: selectedValue,
    selectedOptionBuilder: (context, value) => Text(
      items.firstWhere((i) => i.value == value).label,
    ),
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
    options: items
        .map(
          (item) => ShadOption(value: item.value, child: Text(item.label)),
        )
        .toList(),
  );
}

/// Data class for select dropdown items.
class SelectItem {
  const SelectItem({required this.value, required this.label});

  final String value;
  final String label;
}

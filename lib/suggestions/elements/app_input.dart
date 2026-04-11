import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A text input wrapping [ShadInput] with max-length validation.
class AppInput extends StatelessWidget {
  const AppInput({
    required this.placeholder,
    required this.onChanged,
    this.maxLength = 50,
    this.initialValue,
    super.key,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final String? initialValue;

  @override
  Widget build(BuildContext context) => ShadInput(
    placeholder: Text(placeholder),
    maxLength: maxLength,
    initialValue: initialValue,
    onChanged: onChanged,
  );
}

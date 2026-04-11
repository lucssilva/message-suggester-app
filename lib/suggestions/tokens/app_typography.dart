import 'package:flutter/material.dart';

/// Typography tokens for the suggestions feature.
abstract final class AppTypography {
  /// Headline for the suggestions page.
  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  /// Body text for suggestion cards.
  static const TextStyle body = TextStyle(
    fontSize: 16,
  );

  /// Caption text for labels and hints.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: Colors.grey,
  );

  /// Error message text.
  static const TextStyle error = TextStyle(
    fontSize: 14,
    color: Colors.red,
  );
}

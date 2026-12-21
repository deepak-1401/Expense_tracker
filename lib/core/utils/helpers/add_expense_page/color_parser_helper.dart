import 'package:flutter/material.dart';

class ColorParserHelper {
  static Color colorFromString(String colorString) {
    final cleaned = colorString.trim().replaceFirst('#', '').replaceFirst('0x', '');
    if (cleaned.isEmpty) {
      return const Color(0xFF6366F1);
    }

    final normalized = cleaned.length == 6
        ? 'FF$cleaned'
        : cleaned.length == 8
            ? cleaned
            : 'FF6366F1';

    final parsed = int.tryParse(normalized, radix: 16);
    if (parsed == null) {
      return const Color(0xFF6366F1);
    }
    return Color(parsed);
  }
}

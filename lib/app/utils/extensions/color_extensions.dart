import 'dart:ui';

import 'package:flutter/material.dart';

extension ColorExtension on Color {
  Color darken([double amount = .1]) {
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Color lighten([double amount = .1]) {
    final hsl = HSLColor.fromColor(this);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  Color withAlphaPercent(int percent) {
    return withOpacity(percent / 100.0);
  }

  String toHex() {
    return '#${value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  bool get isDark {
    return ThemeData.estimateBrightnessForColor(this) == Brightness.dark;
  }

  bool get isLight => !isDark;
}

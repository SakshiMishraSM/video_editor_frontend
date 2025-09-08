import 'dart:ui';

import 'package:flutter/material.dart';

class ColorHelper {
  static Color parseHex(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  static String toHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  static Color blend(Color color1, Color color2, double ratio) {
    ratio = ratio.clamp(0.0, 1.0);
    return Color.lerp(color1, color2, ratio) ?? color1;
  }

  static List<Color> generatePalette(Color baseColor, int count) {
    List<Color> palette = [];
    for (int i = 0; i < count; i++) {
      final lightness = (i / (count - 1)) * 0.8 + 0.1;
      final hsl = HSLColor.fromColor(baseColor);
      palette.add(hsl.withLightness(lightness).toColor());
    }
    return palette;
  }

  static Color getContrastColor(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  }

  static bool isValidHex(String hex) {
    final cleanHex = hex.replaceFirst('#', '');
    return RegExp(r'^[0-9A-Fa-f]{6}$|^[0-9A-Fa-f]{8}$').hasMatch(cleanHex);
  }
}

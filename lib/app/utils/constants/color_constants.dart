import 'package:flutter/material.dart';

class ColorConstants {
  // Primary Colors
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color primaryLightColor = Color(0xFF8B8CF8);
  static const Color primaryDarkColor = Color(0xFF4F46E5);
  
  // Secondary Colors
  static const Color secondaryColor = Color(0xFF10B981);
  static const Color secondaryLightColor = Color(0xFF34D399);
  static const Color secondaryDarkColor = Color(0xFF059669);
  
  // Background Colors
  static const Color backgroundColor = Color(0xFFFAFAFA);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);
  
  // Dark Theme Colors
  static const Color darkBackgroundColor = Color(0xFF0F0F23);
  static const Color darkSurfaceColor = Color(0xFF1E1E2E);
  static const Color darkCardColor = Color(0xFF2A2A3E);
  
  // Text Colors
  static const Color textPrimaryColor = Color(0xFF1F2937);
  static const Color textSecondaryColor = Color(0xFF6B7280);
  static const Color textHintColor = Color(0xFF9CA3AF);
  
  // Dark Text Colors
  static const Color darkTextPrimaryColor = Color(0xFFF3F4F6);
  static const Color darkTextSecondaryColor = Color(0xFFD1D5DB);
  static const Color darkTextHintColor = Color(0xFF6B7280);
  
  // Status Colors
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color infoColor = Color(0xFF3B82F6);
  
  // Border & Divider
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color dividerColor = Color(0xFFE5E7EB);
  static const Color darkBorderColor = Color(0xFF374151);
  static const Color darkDividerColor = Color(0xFF374151);
  
  // Editor Specific Colors
  static const Color timelineBackgroundColor = Color(0xFF1F2937);
  static const Color timelineTrackColor = Color(0xFF374151);
  static const Color timelineSelectionColor = Color(0xFF6366F1);
  static const Color layerVideoColor = Color(0xFF3B82F6);
  static const Color layerAudioColor = Color(0xFF10B981);
  static const Color layerImageColor = Color(0xFFF59E0B);
  static const Color layerTextColor = Color(0xFFEF4444);
  static const Color layerEffectColor = Color(0xFF8B5CF6);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, primaryLightColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [darkBackgroundColor, darkSurfaceColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Shadow Colors
  static const Color shadowColor = Color(0x1A000000);
  static const Color darkShadowColor = Color(0x40000000);
  
  // Get layer color by type
  static Color getLayerColor(String layerType) {
    switch (layerType.toLowerCase()) {
      case 'video':
        return layerVideoColor;
      case 'audio':
        return layerAudioColor;
      case 'image':
        return layerImageColor;
      case 'text':
        return layerTextColor;
      case 'effect':
        return layerEffectColor;
      default:
        return textSecondaryColor;
    }
  }
  
  // Material Color Swatch
  static const MaterialColor primarySwatch = MaterialColor(
    0xFF6366F1,
    <int, Color>{
      50: Color(0xFFF0F0FF),
      100: Color(0xFFE0E1FF),
      200: Color(0xFFC7C9FF),
      300: Color(0xFFA5A8FF),
      400: Color(0xFF8B8CF8),
      500: Color(0xFF6366F1),
      600: Color(0xFF4F46E5),
      700: Color(0xFF4338CA),
      800: Color(0xFF3730A3),
      900: Color(0xFF312E81),
    },
  );
}

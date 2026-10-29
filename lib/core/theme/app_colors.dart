import 'package:flutter/material.dart';

/// Кольори з макета Figma.
class AppColors {
  AppColors._();

  static const pageBg = Color(0xFFF5D69D);
  static const bark = Color(0xFF3B2417);
  static const wood = Color(0xFF8B5A2B);
  static const gold = Color(0xFFD49A4B);
  static const grain = Color(0xB8D49A4B);
  static const parchment = Color(0xFFEAC878);
  static const inputBg = Color(0xFFFFE4A1);
  static const cream = Color(0xFFFFF1C1);
  static const yellow = Color(0xFFFFD879);
  static const ink = Color(0xFF2B2018);
  static const muted = Color(0xFF6B4A2F);
  static const green = Color(0xFF5C8A47);
  static const greenDark = Color(0xFF294A28);
  static const greenLight = Color(0xFF86B85A);
  static const taskDone = Color(0xFFB6C77A);
  static const note = Color(0xFFD8B768);
  static const danger = Color(0xFF9C3F32);
  static const accent = Color(0xFFB85F3E);
  static const woodShadow = Color(0xB823150C);
  static const greenShadow = Color(0x9917210F);
}

/// Єдиний піксельний моноширинний стиль тексту (Cousine Bold у макеті).
class AppText {
  AppText._();

  static TextStyle pixel(
    double size,
    Color color, {
    double? height,
    bool underline = false,
    bool strike = false,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontFamily: 'Cousine',
      fontFamilyFallback: const ['Courier New', 'Courier', 'monospace'],
      fontWeight: FontWeight.bold,
      fontSize: size,
      color: color,
      height: height,
      shadows: shadows,
      decorationColor: color,
      decoration: underline
          ? TextDecoration.underline
          : (strike ? TextDecoration.lineThrough : TextDecoration.none),
    );
  }
}

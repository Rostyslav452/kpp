import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Невелика мітка/бейдж
class PixelBadge extends StatelessWidget {
  const PixelBadge(
    this.text, {
    super.key,
    this.color = AppColors.bark,
    this.borderColor = AppColors.gold,
    this.borderWidth = 2,
    this.textColor = AppColors.cream,
    this.fontSize = 11,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
  });

  final String text;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final Color textColor;
  final double fontSize;
  final IconData? icon;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.cream),
            const SizedBox(width: 7),
          ],
          Text(text, style: AppText.pixel(fontSize, textColor)),
        ],
      ),
    );
  }
}

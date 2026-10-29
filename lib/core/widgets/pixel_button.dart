import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Зелена піксельна кнопка підтвердження
class PixelButton extends StatelessWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.width,
    this.height = 56,
    this.fontSize = 16,
    this.borderWidth = 5,
    this.highlight = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double? width;
  final double height;
  final double fontSize;
  final double borderWidth;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.green,
        border: Border.all(color: AppColors.greenDark, width: borderWidth),
        boxShadow: highlight
            ? const [BoxShadow(color: AppColors.greenShadow, offset: Offset(4, 6))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (highlight)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(height: 4, color: AppColors.greenLight),
                ),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 19, color: AppColors.cream),
                      const SizedBox(width: 10),
                    ],
                    Text(label, style: AppText.pixel(fontSize, AppColors.cream)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

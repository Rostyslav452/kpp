import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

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
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double? width;
  final double height;
  final double fontSize;
  final double borderWidth;
  final bool highlight;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.6,
      child: Container(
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
            onTap: enabled ? onPressed : null,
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
                      if (loading) ...[
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.cream),
                        ),
                        const SizedBox(width: 10),
                      ] else if (icon != null) ...[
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
      ),
    );
  }
}

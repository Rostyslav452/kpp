import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

class PixelCheckbox extends StatelessWidget {
  const PixelCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 34,
    this.borderWidth = 4,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double size;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: value ? AppColors.green : AppColors.parchment,
            border: Border.all(color: AppColors.bark, width: borderWidth),
          ),
          child: value
              ? Icon(
                  LucideIcons.check, size: size * 0.6, color: AppColors.cream)
              : null,
        ),
      ),
    );
  }
}

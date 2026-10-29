import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Стилізоване текстове поле: підпис, іконка, поле вводу, підказка знизу
class PixelTextField extends StatelessWidget {
  const PixelTextField({
    super.key,
    required this.label,
    required this.icon,
    this.hint,
    this.initialValue,
    this.helper,
    this.obscureText = false,
  });

  final String label;
  final IconData icon;
  final String? hint;
  final String? initialValue;
  final String? helper;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 8),
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.inputBg,
            border: Border.all(color: AppColors.bark, width: 4),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: AppColors.muted),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: initialValue,
                  obscureText: obscureText,
                  cursorColor: AppColors.bark,
                  style: AppText.pixel(15, AppColors.muted),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: hint,
                    hintStyle: AppText.pixel(15, AppColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 8),
          Text(helper!, style: AppText.pixel(11, AppColors.muted)),
        ],
      ],
    );
  }
}

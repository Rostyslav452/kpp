import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PixelTextField extends StatelessWidget {
  const PixelTextField({
    super.key,
    required this.label,
    required this.icon,
    this.hint,
    this.initialValue,
    this.helper,
    this.obscureText = false,
    this.controller,
    this.validator,
    this.keyboardType,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final String? hint;
  final String? initialValue;
  final String? helper;
  final bool obscureText;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool enabled;

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: color, width: 4),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          obscureText: obscureText,
          validator: validator,
          keyboardType: keyboardType,
          enabled: enabled,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorColor: AppColors.bark,
          style: AppText.pixel(15, AppColors.muted),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.inputBg,
            contentPadding: const EdgeInsets.symmetric(vertical: 19),
            hintText: hint,
            hintStyle: AppText.pixel(15, AppColors.muted),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Icon(icon, size: 19, color: AppColors.muted),
            ),
            prefixIconConstraints: const BoxConstraints(),
            border: _border(AppColors.bark),
            enabledBorder: _border(AppColors.bark),
            focusedBorder: _border(AppColors.bark),
            disabledBorder: _border(AppColors.bark),
            errorBorder: _border(AppColors.danger),
            focusedErrorBorder: _border(AppColors.danger),
            helperText: helper,
            helperStyle: AppText.pixel(11, AppColors.muted),
            helperMaxLines: 2,
            errorStyle: AppText.pixel(11, AppColors.danger),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

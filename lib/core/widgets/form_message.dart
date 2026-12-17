import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class FormMessage extends StatelessWidget {
  const FormMessage(this.text, {super.key, this.isError = true});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.note,
        border: Border.all(color: isError ? AppColors.danger : AppColors.gold, width: 2),
      ),
      child: Text(
        text,
        style: AppText.pixel(11, isError ? AppColors.danger : AppColors.muted, height: 1.4),
      ),
    );
  }
}

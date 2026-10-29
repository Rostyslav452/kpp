import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Підкреслене текстове посилання
class PixelLink extends StatelessWidget {
  const PixelLink(this.text, {super.key, required this.onTap, this.color = AppColors.greenDark});

  final String text;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(text, style: AppText.pixel(11, color, underline: true)),
      ),
    );
  }
}

/// «——— NEW KEEPER? SIGN UP ———»
class LabeledDivider extends StatelessWidget {
  const LabeledDivider({super.key, required this.prompt, required this.link, required this.onLink});

  final String prompt;
  final String link;
  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Container(height: 2, color: AppColors.gold));
    return Row(
      children: [
        line,
        const SizedBox(width: 8),
        Text(prompt, style: AppText.pixel(11, AppColors.muted)),
        const SizedBox(width: 8),
        PixelLink(link, onTap: onLink),
        const SizedBox(width: 8),
        line,
      ],
    );
  }
}

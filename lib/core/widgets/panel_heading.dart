import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import 'pixel_badge.dart';

/// Заголовок панелі: бейдж, назва, підзаголовок
class PanelHeading extends StatelessWidget {
  const PanelHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PixelBadge(
          eyebrow.toUpperCase(),
          color: AppColors.wood,
          borderColor: AppColors.bark,
          borderWidth: 3,
          icon: LucideIcons.map,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.pixel(28, AppColors.ink, height: 1.15),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppText.pixel(13, AppColors.muted, height: 1.45),
        ),
      ],
    );
  }
}

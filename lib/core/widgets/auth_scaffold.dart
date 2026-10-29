import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pixel_badge.dart';
import 'wooden_panel.dart';

/// Спільний каркас для екранів входу та реєстрації
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.statusLabel,
    required this.tagline,
    required this.footer,
    required this.child,
    this.panelWidth = 570,
    this.brandSize = 42,
  });

  final String statusLabel;
  final String tagline;
  final String footer;
  final Widget child;
  final double panelWidth;
  final double brandSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _DesertBackground()),
          Positioned(
            top: 34,
            left: 46,
            child: PixelBadge(statusLabel, borderWidth: 3),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DUNEWARD',
                    style: AppText.pixel(
                      brandSize,
                      AppColors.cream,
                      shadows: const [
                        Shadow(color: Color(0xFF422416), offset: Offset(5, 6)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  PixelBadge(
                    tagline,
                    textColor: AppColors.yellow,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  ),
                  const SizedBox(height: 18),
                  WoodenPanel(
                    width: panelWidth,
                    padding: const EdgeInsets.fromLTRB(40, 28, 40, 32),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: Text(
              footer,
              textAlign: TextAlign.center,
              style: AppText.pixel(
                11,
                AppColors.cream,
                shadows: const [Shadow(color: AppColors.bark, offset: Offset(2, 2))],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesertBackground extends StatelessWidget {
  const _DesertBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Фон експортується з Figma ("Desert landscape") у assets/images/desert.png.
        // Якщо файлу немає — показується градієнт.
        Image.asset(
          'assets/images/desert.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF5D69D), Color(0xFFD49A4B)],
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x1AFFF2A3), Color(0x3D6D301A)],
            ),
          ),
        ),
      ],
    );
  }
}

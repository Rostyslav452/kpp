import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class WoodenPanel extends StatelessWidget {
  const WoodenPanel({
    super.key,
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(32),
    this.fill = false,
  });

  final Widget child;
  final double? width;
  final EdgeInsets padding;

  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: AppColors.wood,
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.bark, width: 8),
        ),
        boxShadow: [BoxShadow(color: AppColors.woodShadow, offset: Offset(8, 10))],
      ),
      child: Stack(
        fit: fill ? StackFit.expand : StackFit.loose,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: padding,
              decoration: const BoxDecoration(
                color: AppColors.parchment,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.bark, width: 4),
                ),
              ),
              child: child,
            ),
          ),
          Positioned(
            top: 3,
            left: 10,
            right: 10,
            child: Container(height: 5, color: AppColors.grain),
          ),
          const Positioned(top: 6, left: 6, child: _Nail()),
          const Positioned(top: 6, right: 6, child: _Nail()),
        ],
      ),
    );
  }
}

class _Nail extends StatelessWidget {
  const _Nail();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        color: AppColors.bark,
        border: Border.fromBorderSide(BorderSide(color: AppColors.gold, width: 2)),
      ),
    );
  }
}

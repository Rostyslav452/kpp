import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pixel_badge.dart';
import 'pixel_checkbox.dart';

/// Картка завдання догляду за рослиною.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.title,
    required this.detail,
    required this.action,
    required this.emoji,
    required this.done,
    required this.onToggle,
  });

  final String title;
  final String detail;
  final String action;
  final String emoji;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: done ? AppColors.taskDone : AppColors.inputBg,
        border: Border.all(color: AppColors.bark, width: 4),
      ),
      child: Row(
        children: [
          PixelCheckbox(value: done, onChanged: (_) => onToggle()),
          const SizedBox(width: 14),
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.cream,
              border: Border.all(color: AppColors.bark, width: 3),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.pixel(16, AppColors.ink, strike: done)),
                const SizedBox(height: 7),
                Text(detail, style: AppText.pixel(11, AppColors.muted)),
              ],
            ),
          ),
          PixelBadge(
            action,
            color: AppColors.wood,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          ),
        ],
      ),
    );
  }
}

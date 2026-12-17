import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../state/auth_provider.dart';
import '../theme/app_colors.dart';

enum AppSection { tasks, plants, addPlant, profile }

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.selected,
    required this.child,
  });

  final AppSection selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _Sidebar(selected: selected),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected});

  final AppSection selected;

  void _go(BuildContext context, AppSection section, String route) {
    if (section != selected) Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 22),
      decoration: const BoxDecoration(
        color: AppColors.bark,
        border: Border(right: BorderSide(color: AppColors.gold, width: 6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              Text(
                'DUNEWARD',
                style: AppText.pixel(
                  26,
                  AppColors.cream,
                  shadows: const [Shadow(color: Color(0x80000000), offset: Offset(3, 4))],
                ),
              ),
              const SizedBox(height: 3),
              Text('PLANT KEEPER GUILD', style: AppText.pixel(9, AppColors.yellow)),
              const SizedBox(height: 24),
              _NavItem(
                label: 'QUEST BOARD',
                icon: LucideIcons.scrollText,
                selected: selected == AppSection.tasks,
                onTap: () => _go(context, AppSection.tasks, '/home'),
              ),
              _NavItem(
                label: 'PLANT SATCHEL',
                icon: LucideIcons.sprout,
                selected: selected == AppSection.plants,
                onTap: () => _go(context, AppSection.plants, '/plants'),
              ),
              _NavItem(
                label: 'ADD PLANT',
                icon: LucideIcons.squarePlus,
                selected: selected == AppSection.addPlant,
                onTap: () => _go(context, AppSection.addPlant, '/plants/add'),
              ),
              _NavItem(
                label: 'CHARACTER',
                icon: LucideIcons.userRound,
                selected: selected == AppSection.profile,
                onTap: () => _go(context, AppSection.profile, '/profile'),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.wood,
              border: Border.all(color: AppColors.gold, width: 3),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.parchment,
                    border: Border.all(color: AppColors.bark, width: 3),
                  ),
                  child: const Icon(LucideIcons.userRound, size: 18, color: AppColors.bark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Consumer<AuthProvider>(
                    builder: (context, auth, _) => Text(
                      auth.displayName.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: AppText.pixel(11, AppColors.cream),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MouseRegion(
        cursor: onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.green : AppColors.wood,
              border: Border.all(
                color: selected ? AppColors.yellow : AppColors.gold,
                width: 3,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.bark,
                    border: Border.all(color: AppColors.gold, width: 2),
                  ),
                  child: Icon(icon, size: 17, color: AppColors.cream),
                ),
                const SizedBox(width: 11),
                Text(label, style: AppText.pixel(11, AppColors.cream)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

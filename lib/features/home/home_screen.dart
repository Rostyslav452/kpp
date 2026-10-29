import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

class _Task {
  _Task(this.title, this.detail, this.action, this.emoji, {this.done = false});

  final String title;
  final String detail;
  final String action;
  final String emoji;
  bool done;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Hardcoded-дані замість запиту до сервера.
  static const String _userName = 'Mara Dune';

  final List<_Task> _tasks = [
    _Task('Sunny the Aloe', 'Kitchen windowsill · 250 ml', 'WATERING', '🪴', done: true),
    _Task('Fernie', 'Bath room · 8 gentle sprays', 'MISTING', '🌿'),
    _Task('Desert Rose', 'Studio shelf · quarter turn', 'ROTATION', '🌺'),
  ];

  int get _doneCount => _tasks.where((t) => t.done).length;

  @override
  Widget build(BuildContext context) {
    final progress = '$_doneCount OF ${_tasks.length} TASKS COMPLETE';

    return AppShell(
      selected: AppSection.tasks,
      userName: _userName.toUpperCase(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DAILY TASKS',
              style: AppText.pixel(
                34,
                AppColors.ink,
                shadows: const [Shadow(color: Color(0x66FFFFFF), offset: Offset(2, 2))],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: WoodenPanel(
                      fill: true,
                      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 30),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("TODAY'S CARE TASKS",
                                        style: AppText.pixel(24, AppColors.ink)),
                                    const SizedBox(height: 4),
                                    Text(progress, style: AppText.pixel(11, AppColors.muted)),
                                  ],
                                ),
                                const PixelBadge(
                                  'OCT 22',
                                  color: AppColors.wood,
                                  borderColor: AppColors.bark,
                                  borderWidth: 3,
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            for (final task in _tasks) ...[
                              TaskCard(
                                title: task.title,
                                detail: task.detail,
                                action: task.action,
                                emoji: task.emoji,
                                done: task.done,
                                onToggle: () => setState(() => task.done = !task.done),
                              ),
                              const SizedBox(height: 14),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(progress, style: AppText.pixel(11, AppColors.muted)),
                                PixelButton(
                                  label: 'Complete all',
                                  width: 190,
                                  onPressed: () => setState(() {
                                    for (final t in _tasks) {
                                      t.done = true;
                                    }
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(width: 300, child: _TipCard()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        border: Border.all(color: AppColors.bark, width: 5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("KEEPER'S NOTE", style: AppText.pixel(11, AppColors.accent)),
          const SizedBox(height: 12),
          Text(
            'Check the soil one knuckle deep before watering. '
            'Dry roots earn no points—but soggy roots lose hearts.',
            style: AppText.pixel(13, AppColors.ink, height: 1.55),
          ),
        ],
      ),
    );
  }
}

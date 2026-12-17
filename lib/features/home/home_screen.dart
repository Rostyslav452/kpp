import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import '../../state/plants_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantsProvider>();
    final tasks = provider.todayTasks;
    final doneCount = tasks.where(PlantsProvider.wateredToday).length;
    final progress = '$doneCount OF ${tasks.length} TASKS COMPLETE';
    final now = DateTime.now();

    return AppShell(
      selected: AppSection.tasks,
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
                                PixelBadge(
                                  '${_months[now.month - 1]} ${now.day}',
                                  color: AppColors.wood,
                                  borderColor: AppColors.bark,
                                  borderWidth: 3,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            if (provider.loading)
                              const Center(child: CircularProgressIndicator(color: AppColors.green))
                            else if (tasks.isEmpty)
                              Text('No plants need care today.',
                                  style: AppText.pixel(13, AppColors.muted)),
                            for (final plant in tasks) ...[
                              TaskCard(
                                title: plant.name,
                                detail: '${plant.location} · every ${plant.wateringIntervalDays} days',
                                action: 'WATERING',
                                emoji: '🪴',
                                done: PlantsProvider.wateredToday(plant),
                                onToggle: () {
                                  if (!PlantsProvider.wateredToday(plant)) provider.water(plant);
                                },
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
                                  loading: provider.saving,
                                  onPressed: () {
                                    for (final plant in tasks) {
                                      if (!PlantsProvider.wateredToday(plant)) provider.water(plant);
                                    }
                                  },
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

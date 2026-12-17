import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/plant.dart';
import '../../state/plants_provider.dart';
import 'plant_details_screen.dart';
import 'plant_form_screen.dart';

class PlantsScreen extends StatelessWidget {
  const PlantsScreen({super.key});

  static const routeName = '/plants';

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selected: AppSection.plants,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PLANT SATCHEL',
                    style: AppText.pixel(
                      34,
                      AppColors.ink,
                      shadows: const [Shadow(color: Color(0x66FFFFFF), offset: Offset(2, 2))],
                    ),
                  ),
                ),
                PixelButton(
                  label: 'Add Plant',
                  icon: LucideIcons.plus,
                  width: 180,
                  onPressed: () => Navigator.pushReplacementNamed(context, PlantFormScreen.routeName),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _SearchField(),
            const SizedBox(height: 22),
            Expanded(
              child: Consumer<PlantsProvider>(
                builder: (context, provider, _) {
                  if (provider.loading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.green));
                  }
                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FormMessage(provider.error!),
                          const SizedBox(height: 14),
                          PixelButton(label: 'Retry', width: 160, onPressed: provider.retry),
                        ],
                      ),
                    );
                  }
                  if (provider.plants.isEmpty) {
                    return Center(
                      child: Text('No plants found.', style: AppText.pixel(13, AppColors.muted)),
                    );
                  }
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 280,
                      mainAxisExtent: 250,
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                    ),
                    itemCount: provider.plants.length,
                    itemBuilder: (context, index) => _PlantCard(plant: provider.plants[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      child: TextField(
        onChanged: context.read<PlantsProvider>().search,
        cursorColor: AppColors.bark,
        style: AppText.pixel(13, AppColors.ink),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.inputBg,
          hintText: 'SEARCH YOUR SATCHEL...',
          hintStyle: AppText.pixel(12, AppColors.muted),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Icon(LucideIcons.search, size: 17, color: AppColors.muted),
          ),
          prefixIconConstraints: const BoxConstraints(),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: AppColors.bark, width: 4),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: AppColors.bark, width: 4),
          ),
        ),
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: PlantDetailsScreen.routeName),
            builder: (_) => PlantDetailsScreen(plantId: plant.id),
          ),
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.wood,
            border: Border.fromBorderSide(BorderSide(color: AppColors.bark, width: 5)),
            boxShadow: [BoxShadow(color: AppColors.woodShadow, offset: Offset(5, 6))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    border: Border.all(color: AppColors.gold, width: 4),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: NetworkPhoto(url: plant.photoUrl, fallbackSize: 64),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plant.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.pixel(14, AppColors.cream)),
                          const SizedBox(height: 3),
                          Text(plant.species.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.pixel(9, AppColors.yellow)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PixelBadge(
                      plant.location.toUpperCase(),
                      fontSize: 9,
                      icon: LucideIcons.mapPin,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

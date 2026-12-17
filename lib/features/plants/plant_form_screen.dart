import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/plant.dart';
import '../../data/storage_repository.dart';
import '../../state/auth_provider.dart';
import '../../state/plants_provider.dart';

class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({super.key, this.plantId});

  static const routeName = '/plants/add';
  static const editRouteName = '/plants/edit';

  final String? plantId;

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  static const _lights = ['Low', 'Medium', 'Bright'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _species = TextEditingController();
  final _location = TextEditingController();
  final _water = TextEditingController();
  final _rules = TextEditingController();
  Plant? _plant;
  String _light = 'Medium';
  PickedImage? _photo;
  String? _photoError;

  bool get _isEdit => _plant != null;

  @override
  void initState() {
    super.initState();
    context.read<PlantsProvider>().clearSaveError();
    final plant = widget.plantId == null
        ? null
        : context.read<PlantsProvider>().byId(widget.plantId!);
    if (plant == null) return;
    _plant = plant;
    _name.text = plant.name;
    _species.text = plant.species;
    _location.text = plant.location;
    _water.text = plant.wateringIntervalDays.toString();
    _rules.text = plant.notes;
    _light = plant.lightRequirement;
  }

  @override
  void dispose() {
    _name.dispose();
    _species.dispose();
    _location.dispose();
    _water.dispose();
    _rules.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? _days(String? value) {
    final days = int.tryParse(value?.trim() ?? '');
    if (days == null) return 'Enter a number of days';
    if (days < 1 || days > 60) return 'Use a value from 1 to 60';
    return null;
  }

  void _cancel() {
    if (_isEdit) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/plants');
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await pickImage();
      if (photo == null) return;
      setState(() {
        _photo = photo;
        _photoError = null;
      });
    } on ImagePickException catch (e) {
      setState(() => _photoError = e.message);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final plant = Plant(
      id: _plant?.id ?? '',
      userId: context.read<AuthProvider>().user!.uid,
      name: _name.text.trim(),
      species: _species.text.trim(),
      location: _location.text.trim(),
      wateringIntervalDays: int.parse(_water.text.trim()),
      lightRequirement: _light,
      notes: _rules.text.trim(),
      photoUrl: _plant?.photoUrl,
      lastWateredAt: _plant?.lastWateredAt,
    );
    final success = await context.read<PlantsProvider>().savePlant(plant, photo: _photo);
    if (!success || !mounted) return;
    if (_isEdit) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/plants');
    }
  }

  Widget _picker(List<String> options, String value, ValueChanged<String> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          GestureDetector(
            onTap: () => setState(() => onPick(option)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: option == value ? AppColors.green : AppColors.inputBg,
                border: Border.all(color: AppColors.bark, width: 3),
              ),
              child: Text(
                option,
                style: AppText.pixel(13, option == value ? AppColors.cream : AppColors.ink),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selected: _isEdit ? AppSection.plants : AppSection.addPlant,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'EDIT COMPANION' : 'ADD A NEW COMPANION',
              style: AppText.pixel(
                34,
                AppColors.ink,
                shadows: const [Shadow(color: Color(0x66FFFFFF), offset: Offset(2, 2))],
              ),
            ),
            const SizedBox(height: 6),
            Text('Register a plant and begin its care quest',
                style: AppText.pixel(13, AppColors.muted)),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: WoodenPanel(
                      child: Form(
                        key: _formKey,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 250, child: _buildPhoto()),
                            const SizedBox(width: 30),
                            Expanded(child: _buildDetails()),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('PLANT PHOTO', style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _pickPhoto,
          child: Container(
            height: 240,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              border: Border.all(color: AppColors.bark, width: 4),
            ),
            child: _photo == null && _plant?.photoUrl == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.imagePlus, size: 40, color: AppColors.wood),
                      const SizedBox(height: 12),
                      Text('Click to upload',
                          textAlign: TextAlign.center, style: AppText.pixel(13, AppColors.ink)),
                      const SizedBox(height: 4),
                      Text('JPEG · PNG · UNDER 5MB',
                          textAlign: TextAlign.center, style: AppText.pixel(10, AppColors.muted)),
                    ],
                  )
                : NetworkPhoto(url: _plant?.photoUrl, bytes: _photo?.bytes),
          ),
        ),
        const SizedBox(height: 10),
        Center(child: PixelLink('CHOOSE PHOTO', onTap: _pickPhoto)),
        if (_photoError != null) ...[
          const SizedBox(height: 10),
          FormMessage(_photoError!),
        ],
      ],
    );
  }

  Widget _buildDetails() {
    final provider = context.watch<PlantsProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('PLANT DETAILS', style: AppText.pixel(22, AppColors.ink)),
        const SizedBox(height: 4),
        Text('Use this form to create or edit a plant record.',
            style: AppText.pixel(11, AppColors.muted)),
        const SizedBox(height: 16),
        PixelTextField(
          label: 'Plant Name',
          icon: LucideIcons.sprout,
          hint: 'e.g. Sunny',
          controller: _name,
          validator: _required,
        ),
        const SizedBox(height: 14),
        PixelTextField(
          label: 'Species',
          icon: LucideIcons.leaf,
          hint: 'e.g. Aloe vera',
          controller: _species,
          validator: _required,
        ),
        const SizedBox(height: 14),
        PixelTextField(
          label: 'Location / Room',
          icon: LucideIcons.mapPin,
          hint: 'e.g. Kitchen windowsill',
          controller: _location,
          validator: _required,
        ),
        const SizedBox(height: 14),
        PixelTextField(
          label: 'Watering Interval (days)',
          icon: LucideIcons.droplets,
          hint: '7',
          controller: _water,
          keyboardType: TextInputType.number,
          validator: _days,
        ),
        const SizedBox(height: 14),
        PixelTextField(
          label: 'Care Notes',
          icon: LucideIcons.scrollText,
          hint: 'Water when the top soil is dry',
          controller: _rules,
          validator: _required,
        ),
        const SizedBox(height: 14),
        Text('Light', style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 8),
        _picker(_lights, _light, (v) => _light = v),
        const SizedBox(height: 22),
        if (provider.saveError != null) ...[
          FormMessage(provider.saveError!),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            PixelLink('CANCEL', onTap: _cancel),
            const Spacer(),
            PixelButton(
              label: provider.saving ? 'Saving...' : 'Save Plant',
              icon: LucideIcons.save,
              width: 200,
              loading: provider.saving,
              onPressed: _save,
            ),
          ],
        ),
      ],
    );
  }
}

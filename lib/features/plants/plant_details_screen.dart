import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/care_log.dart';
import '../../data/models/plant.dart';
import '../../data/storage_repository.dart';
import '../../state/plants_provider.dart';
import 'plant_form_screen.dart';

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

class PlantDetailsScreen extends StatefulWidget {
  const PlantDetailsScreen({super.key, required this.plantId});

  static const routeName = '/plants/details';

  final String plantId;

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen> {
  late final Stream<List<CareLog>> _logs;

  @override
  void initState() {
    super.initState();
    _logs = context.read<PlantsProvider>().careLogs(widget.plantId);
  }

  Future<void> _addRecord(Plant plant) async {
    final result = await showDialog<(CareLog, PickedImage?)>(
      context: context,
      builder: (_) => const _AddRecordDialog(),
    );
    if (result == null || !mounted) return;
    await context.read<PlantsProvider>().addCareLog(plant, result.$1, photo: result.$2);
  }

  Future<void> _delete(Plant plant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.parchment,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.bark, width: 4),
        ),
        title: Text('Remove ${plant.name}?', style: AppText.pixel(18, AppColors.ink)),
        content: Text('The plant and its care journal will be deleted.',
            style: AppText.pixel(12, AppColors.muted)),
        actions: [
          PixelLink('CANCEL', onTap: () => Navigator.pop(context, false)),
          const SizedBox(width: 12),
          PixelLink('DELETE', color: AppColors.danger, onTap: () => Navigator.pop(context, true)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final success = await context.read<PlantsProvider>().deletePlant(plant.id);
    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantsProvider>();
    final plant = provider.byId(widget.plantId);

    return AppShell(
      selected: AppSection.plants,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 30),
        child: plant == null
            ? Center(child: Text('Plant not found.', style: AppText.pixel(13, AppColors.muted)))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PixelLink('← BACK TO SATCHEL', onTap: () => Navigator.pop(context)),
                  const SizedBox(height: 12),
                  Text(
                    plant.name.toUpperCase(),
                    style: AppText.pixel(
                      34,
                      AppColors.ink,
                      shadows: const [Shadow(color: Color(0x66FFFFFF), offset: Offset(2, 2))],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('${plant.species} · ${plant.location}',
                      style: AppText.pixel(13, AppColors.muted)),
                  if (provider.saveError != null) ...[
                    const SizedBox(height: 12),
                    FormMessage(provider.saveError!),
                  ],
                  const SizedBox(height: 22),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInfo(plant, provider.saving)),
                        const SizedBox(width: 28),
                        SizedBox(width: 340, child: _buildJournal(plant, provider.saving)),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildInfo(Plant plant, bool saving) {
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(width: 130, child: Text(label, style: AppText.pixel(11, AppColors.muted))),
              Expanded(child: Text(value, style: AppText.pixel(13, AppColors.ink))),
            ],
          ),
        );

    return WoodenPanel(
      fill: true,
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 260,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                border: Border.all(color: AppColors.bark, width: 4),
              ),
              child: NetworkPhoto(url: plant.photoUrl, fallbackSize: 110),
            ),
            const SizedBox(height: 20),
            row('LIGHT', plant.lightRequirement),
            row('WATERING', 'Every ${plant.wateringIntervalDays} days'),
            row('LAST WATERED',
                plant.lastWateredAt == null ? 'Never' : _formatDate(plant.lastWateredAt!)),
            const SizedBox(height: 6),
            Text('CARE RULES', style: AppText.pixel(11, AppColors.muted)),
            const SizedBox(height: 8),
            FormMessage(plant.notes, isError: false),
            const SizedBox(height: 20),
            Row(
              children: [
                PixelButton(
                  label: 'Edit',
                  icon: LucideIcons.pencil,
                  width: 130,
                  onPressed: saving
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              settings: const RouteSettings(name: PlantFormScreen.editRouteName),
                              builder: (_) => PlantFormScreen(plantId: plant.id),
                            ),
                          ),
                ),
                const SizedBox(width: 20),
                PixelLink('DELETE PLANT',
                    color: AppColors.danger, onTap: saving ? () {} : () => _delete(plant)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJournal(Plant plant, bool saving) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: AppColors.parchment,
        border: Border.fromBorderSide(BorderSide(color: AppColors.bark, width: 5)),
        boxShadow: [BoxShadow(color: AppColors.woodShadow, offset: Offset(5, 6))],
      ),
      child: StreamBuilder<List<CareLog>>(
        stream: _logs,
        builder: (context, snapshot) {
          final logs = snapshot.data ?? const <CareLog>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('CARE HISTORY FEED', style: AppText.pixel(18, AppColors.ink)),
              const SizedBox(height: 4),
              Text('${logs.length} CARE ACTIONS LOGGED', style: AppText.pixel(10, AppColors.muted)),
              const SizedBox(height: 14),
              Flexible(child: _buildLogs(snapshot, logs)),
              const SizedBox(height: 16),
              PixelButton(
                label: saving ? 'Saving...' : 'Add Record',
                icon: LucideIcons.plus,
                loading: saving,
                onPressed: () => _addRecord(plant),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogs(AsyncSnapshot<List<CareLog>> snapshot, List<CareLog> logs) {
    if (snapshot.hasError) {
      return Text('Could not load the journal.', style: AppText.pixel(11, AppColors.danger));
    }
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green));
    }
    if (logs.isEmpty) {
      return Text('No procedures logged yet.', style: AppText.pixel(11, AppColors.muted));
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: logs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final log = logs[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: index == 0 ? AppColors.green : AppColors.wood,
                border: Border.all(color: AppColors.bark, width: 3),
              ),
              child: const Icon(LucideIcons.sprout, size: 13, color: AppColors.cream),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_formatDate(log.dateTime), style: AppText.pixel(9, AppColors.accent)),
                  const SizedBox(height: 2),
                  Text(log.actionType, style: AppText.pixel(13, AppColors.ink)),
                  if (log.comment.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(log.comment, style: AppText.pixel(10, AppColors.muted)),
                  ],
                  if (log.photoUrl != null) ...[
                    const SizedBox(height: 6),
                    SizedBox(width: 120, height: 80, child: NetworkPhoto(url: log.photoUrl)),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AddRecordDialog extends StatefulWidget {
  const _AddRecordDialog();

  @override
  State<_AddRecordDialog> createState() => _AddRecordDialogState();
}

class _AddRecordDialogState extends State<_AddRecordDialog> {
  static const _actions = ['Watered', 'Misted', 'Fed', 'Rotated', 'Pruned', 'Repotted'];

  final _comment = TextEditingController();
  String _action = _actions.first;
  DateTime _date = DateTime.now();
  PickedImage? _photo;
  String? _photoError;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(side: BorderSide(color: AppColors.bark, width: 4)),
      title: Text('ADD RECORD', style: AppText.pixel(20, AppColors.ink)),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Procedure', style: AppText.pixel(13, AppColors.ink)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  border: Border.all(color: AppColors.bark, width: 4),
                ),
                child: DropdownButton<String>(
                  value: _action,
                  isExpanded: true,
                  underline: const SizedBox(),
                  dropdownColor: AppColors.inputBg,
                  style: AppText.pixel(14, AppColors.ink),
                  items: [
                    for (final action in _actions)
                      DropdownMenuItem(value: action, child: Text(action)),
                  ],
                  onChanged: (value) => setState(() => _action = value!),
                ),
              ),
              const SizedBox(height: 16),
              Text('Date', style: AppText.pixel(13, AppColors.ink)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    border: Border.all(color: AppColors.bark, width: 4),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.calendar, size: 18, color: AppColors.muted),
                      const SizedBox(width: 10),
                      Text(_formatDate(_date), style: AppText.pixel(14, AppColors.ink)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PixelTextField(
                label: 'Comment',
                icon: LucideIcons.messageSquare,
                hint: '250 ml, soil evenly damp',
                controller: _comment,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  PixelLink(_photo == null ? 'ATTACH PHOTO' : 'CHANGE PHOTO', onTap: _pickPhoto),
                  const SizedBox(width: 12),
                  if (_photo != null)
                    SizedBox(width: 60, height: 44, child: NetworkPhoto(url: null, bytes: _photo!.bytes)),
                ],
              ),
              if (_photoError != null) ...[
                const SizedBox(height: 10),
                FormMessage(_photoError!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        PixelLink('CANCEL', onTap: () => Navigator.pop(context)),
        const SizedBox(width: 12),
        PixelButton(
          label: 'Save',
          width: 120,
          height: 46,
          fontSize: 14,
          onPressed: () => Navigator.pop(
            context,
            (CareLog(actionType: _action, dateTime: _date, comment: _comment.text.trim()), _photo),
          ),
        ),
      ],
    );
  }
}

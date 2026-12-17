import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'package:provider/provider.dart';
import '../../data/settings_storage.dart';
import '../../data/storage_repository.dart';
import '../../state/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  String? _photoUrl;
  PickedImage? _avatar;
  String? _avatarError;
  bool _saved = false;
  bool _reminders = true;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name.text = user?.displayName ?? '';
    _photoUrl = user?.photoURL;
    _reminders = context.read<SettingsStorage>().remindersEnabled;
  }

  Future<void> _toggleReminders(bool value) async {
    setState(() => _reminders = value);
    await context.read<SettingsStorage>().setRemindersEnabled(value);
  }

  AuthProvider get _auth => context.watch<AuthProvider>();
  bool get _saving => _auth.loading;

  @override
  void dispose() {
    _name.dispose();
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final image = await pickImage();
      if (image == null) return;
      setState(() {
        _avatar = image;
        _avatarError = null;
      });
    } on ImagePickException catch (e) {
      setState(() => _avatarError = e.message);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context.read<AuthProvider>().saveProfile(
          name: _name.text,
          avatar: _avatar,
          currentPassword: _oldPassword.text,
          newPassword: _newPassword.text,
        );
    if (!success || !mounted) return;
    _oldPassword.clear();
    _newPassword.clear();
    _confirmPassword.clear();
    setState(() {
      _photoUrl = context.read<AuthProvider>().user?.photoURL;
      _avatar = null;
      _saved = true;
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  Future<void> _signOut() async {
    await context.read<AuthProvider>().signOut();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _sendTestError() async {
    try {
      throw StateError('Duneward test error from profile screen');
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test error sent to Sentry')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selected: AppSection.profile,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ACCOUNT / PROFILE SETTINGS',
              style: AppText.pixel(
                34,
                AppColors.ink,
                shadows: const [Shadow(color: Color(0x66FFFFFF), offset: Offset(2, 2))],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Update your identity, password, and avatar from one place.',
              style: AppText.pixel(13, AppColors.muted),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 920),
                        child: WoodenPanel(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 288, child: _buildAvatarColumn()),
                              const SizedBox(width: 34),
                              Expanded(child: _buildForm()),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_saved)
                    Positioned(bottom: 8, right: 20, child: _buildToast()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('PROFILE PREVIEW', style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 14),
        Text('Avatar Upload', style: AppText.pixel(13, AppColors.ink)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.inputBg,
            border: Border.all(color: AppColors.bark, width: 4),
          ),
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.parchment,
                  border: Border.all(color: AppColors.bark, width: 4),
                ),
                child: NetworkPhoto(
                  url: _photoUrl,
                  bytes: _avatar?.bytes,
                  fallback: '🧑‍🌾',
                  fallbackSize: 52,
                ),
              ),
              const SizedBox(height: 12),
              Text('JPG/PNG under 5MB',
                  textAlign: TextAlign.center, style: AppText.pixel(13, AppColors.ink)),
              const SizedBox(height: 4),
              Text('Click to upload an avatar',
                  textAlign: TextAlign.center, style: AppText.pixel(11, AppColors.muted)),
              const SizedBox(height: 12),
              PixelButton(
                label: 'Browse files',
                width: 220,
                height: 44,
                fontSize: 13,
                borderWidth: 4,
                highlight: false,
                onPressed: _saving ? null : _pickAvatar,
              ),
              if (_avatarError != null) ...[
                const SizedBox(height: 10),
                FormMessage(_avatarError!),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.wood,
            border: Border.all(color: AppColors.bark, width: 4),
          ),
          child: Text(_auth.displayName.toUpperCase(), style: AppText.pixel(13, AppColors.cream)),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ACCOUNT SETTINGS', style: AppText.pixel(24, AppColors.ink)),
          const SizedBox(height: 6),
          Text(
            'Update your identity, password, and avatar from one place.',
            style: AppText.pixel(11, AppColors.muted, height: 1.45),
          ),
          const SizedBox(height: 18),
          PixelTextField(
            label: 'Full Name',
            icon: LucideIcons.userRound,
            controller: _name,
            validator: Validators.name,
            enabled: !_saving,
          ),
          const SizedBox(height: 18),
          PixelTextField(
            label: 'Email',
            icon: LucideIcons.mail,
            initialValue: _auth.user?.email ?? '',
            enabled: false,
          ),
          const SizedBox(height: 18),
          PixelTextField(
            label: 'Old Password',
            icon: LucideIcons.keyRound,
            hint: '••••••••••••',
            obscureText: true,
            helper: 'Leave password fields empty to keep your current password.',
            controller: _oldPassword,
            enabled: !_saving,
            validator: (value) => _newPassword.text.isNotEmpty && (value == null || value.isEmpty)
                ? 'Enter your old password to change it'
                : null,
          ),
          const SizedBox(height: 18),
          PixelTextField(
            label: 'New Password',
            icon: LucideIcons.keyRound,
            hint: '••••••••••••',
            obscureText: true,
            controller: _newPassword,
            enabled: !_saving,
            validator: (value) =>
                value == null || value.isEmpty ? null : Validators.password(value),
          ),
          const SizedBox(height: 18),
          PixelTextField(
            label: 'Confirm New Password',
            icon: LucideIcons.shieldCheck,
            hint: '••••••••••••',
            obscureText: true,
            controller: _confirmPassword,
            enabled: !_saving,
            validator: Validators.confirmPassword(() => _newPassword.text),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.note,
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: Row(
              children: [
                PixelCheckbox(value: _reminders, size: 28, borderWidth: 3, onChanged: _toggleReminders),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DAILY QUEST SCROLLS', style: AppText.pixel(12, AppColors.ink)),
                    const SizedBox(height: 3),
                    Text('Send reminders at sunrise.', style: AppText.pixel(10, AppColors.muted)),
                  ],
                ),
              ],
            ),
          ),
          if (_auth.error != null) ...[
            const SizedBox(height: 18),
            FormMessage(_auth.error!),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 16,
                  children: [
                    PixelLink('SIGN OUT', color: AppColors.danger, onTap: _signOut),
                    if (kDebugMode) PixelLink('SEND TEST ERROR', onTap: _sendTestError),
                  ],
                ),
              ),
              PixelButton(
                label: _saving ? 'Saving...' : 'Save Changes',
                icon: LucideIcons.save,
                width: 200,
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToast() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.green,
        border: Border.all(color: AppColors.greenDark, width: 4),
        boxShadow: const [BoxShadow(color: AppColors.greenShadow, offset: Offset(4, 6))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.greenLight,
              border: Border.all(color: AppColors.greenDark, width: 3),
            ),
            child: const Icon(
              LucideIcons.check, size: 16, color: AppColors.cream),
          ),
          const SizedBox(width: 12),
          Text('Profile updated successfully', style: AppText.pixel(13, AppColors.cream)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Hardcoded-дані користувача.
  static const String _userName = 'Mara Dune';
  static const String _userEmail = 'mara@duneward.com';

  bool _notifications = true;
  bool _saved = false;

  void _save() {
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selected: AppSection.profile,
      userName: _userName.toUpperCase(),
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
          height: 264,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.inputBg,
            border: Border.all(color: AppColors.bark, width: 4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.parchment,
                  border: Border.all(color: AppColors.bark, width: 4),
                ),
                child: const Text('🧑‍🌾', style: TextStyle(fontSize: 52)),
              ),
              const SizedBox(height: 12),
              Text('Drag & drop JPG/PNG under 5MB',
                  textAlign: TextAlign.center,
                  style: AppText.pixel(13, AppColors.ink)),
              const SizedBox(height: 4),
              Text('Click to upload an avatar',
                  textAlign: TextAlign.center,
                  style: AppText.pixel(11, AppColors.muted)),
              const SizedBox(height: 12),
              PixelButton(
                label: 'Browse files',
                width: 220,
                height: 44,
                fontSize: 13,
                borderWidth: 4,
                highlight: false,
                onPressed: () {},
              ),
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
          child: Text(_userName.toUpperCase(), style: AppText.pixel(13, AppColors.cream)),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('ACCOUNT SETTINGS', style: AppText.pixel(24, AppColors.ink)),
        const SizedBox(height: 6),
        Text(
          'Update your identity, password, and avatar from one place.',
          style: AppText.pixel(11, AppColors.muted, height: 1.45),
        ),
        const SizedBox(height: 18),
        const PixelTextField(
          label: 'Full Name',
          icon: LucideIcons.userRound,
          initialValue: _userName,
        ),
        const SizedBox(height: 18),
        const PixelTextField(
          label: 'Email',
          icon: LucideIcons.mail,
          initialValue: _userEmail,
        ),
        const SizedBox(height: 18),
        // Заміна пароля: старий + новий.
        const PixelTextField(
          label: 'Old Password',
          icon: LucideIcons.keyRound,
          hint: '••••••••••••',
          obscureText: true,
          helper: 'Leave unchanged to keep your current password.',
        ),
        const SizedBox(height: 18),
        const PixelTextField(
          label: 'New Password',
          icon: LucideIcons.keyRound,
          hint: '••••••••••••',
          obscureText: true,
        ),
        const SizedBox(height: 18),
      
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: PixelLink(
                  'SIGN OUT',
                  color: AppColors.danger,
                  onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                ),
              ),
            ),
            PixelButton(
              label: 'Save Changes',
              icon: LucideIcons.save,
              width: 200,
              onPressed: _save,
            ),
          ],
        ),
      ],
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

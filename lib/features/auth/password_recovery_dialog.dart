import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

/// Відкриває модальне вікно відновлення пароля.
Future<void> showPasswordRecoveryDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xCC160F0B),
    builder: (_) => const PasswordRecoveryDialog(),
  );
}

class PasswordRecoveryDialog extends StatefulWidget {
  const PasswordRecoveryDialog({super.key});

  @override
  State<PasswordRecoveryDialog> createState() => _PasswordRecoveryDialogState();
}

class _PasswordRecoveryDialogState extends State<PasswordRecoveryDialog> {
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(40),
      child: SizedBox(
        width: 560,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            WoodenPanel(
              padding: const EdgeInsets.fromLTRB(40, 32, 40, 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PanelHeading(
                    eyebrow: 'Password recovery',
                    title: 'Lost Your Map?',
                    subtitle:
                        'Tell the courier where to deliver your recovery scroll. It should arrive within a few minutes.',
                  ),
                  const SizedBox(height: 24),
                  const PixelTextField(
                    label: 'Email',
                    icon: LucideIcons.mail,
                    hint: 'name@domain.com',
                  ),
                  const SizedBox(height: 18),
                  PixelButton(
                    label: 'Reset Password',
                    icon: LucideIcons.scrollText,
                    // Без бізнес-логіки: лише показуємо, що лист "відправлено".
                    onPressed: () => setState(() => _sent = true),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.note,
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                    child: Text(
                      _sent
                          ? 'The courier is on the way! Check your inbox.'
                          : 'Check your spam satchel if the courier takes a wrong turn.',
                      style: AppText.pixel(11, AppColors.muted, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: PixelLink(
                      '← RETURN TO LOG IN',
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.bark,
                    border: Border.all(color: AppColors.yellow, width: 4),
                    boxShadow: const [
                      BoxShadow(color: Color(0x80000000), offset: Offset(4, 5)),
                    ],
                  ),
                  child: const Icon(Icons.close, color: AppColors.cream),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

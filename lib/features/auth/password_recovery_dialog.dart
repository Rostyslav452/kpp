import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/auth_repository.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  bool _sent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await authRepository.sendPasswordReset(email: _email.text);
      if (mounted) setState(() => _sent = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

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
              child: Form(
                key: _formKey,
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
                  PixelTextField(
                    label: 'Email',
                    icon: LucideIcons.mail,
                    hint: 'name@domain.com',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    enabled: !_loading,
                  ),
                  const SizedBox(height: 18),
                  PixelButton(
                    label: _loading ? 'Sending...' : 'Reset Password',
                    icon: LucideIcons.scrollText,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 18),
                  if (_error != null)
                    FormMessage(_error!)
                  else
                    FormMessage(
                      _sent
                          ? 'The courier is on the way! If an account exists for this email, check your inbox.'
                          : 'Check your spam satchel if the courier takes a wrong turn.',
                      isError: false,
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

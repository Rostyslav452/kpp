import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/widgets/widgets.dart';
import 'password_recovery_dialog.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      statusLabel: '◉ RETURNING KEEPER',
      tagline: 'PLANT KEEPER GUILD',
      footer: 'GENTLE REMINDERS · HEALTHIER PLANTS · CALMER DAYS',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHeading(
            eyebrow: 'Guild access',
            title: 'Welcome Back, Keeper',
            subtitle: 'Open your field journal and tend the plants waiting at home.',
          ),
          const SizedBox(height: 22),
          const PixelTextField(
            label: 'Email',
            icon: LucideIcons.mail,
            hint: 'name@domain.com',
          ),
          const SizedBox(height: 17),
          const PixelTextField(
            label: 'Password',
            icon: LucideIcons.lockKeyhole,
            hint: '••••••••••••',
            obscureText: true,
            helper: 'Min 8 characters',
          ),
          const SizedBox(height: 17),
          Align(
            alignment: Alignment.centerRight,
            child: PixelLink(
              'LOST YOUR MAP?',
              onTap: () => showPasswordRecoveryDialog(context),
            ),
          ),
          const SizedBox(height: 17),
          PixelButton(
            label: 'Sign In',
            icon: LucideIcons.doorOpen,
            // Без бізнес-логіки: одразу відкриваємо головну сторінку.
            onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
          ),
          const SizedBox(height: 17),
          LabeledDivider(
            prompt: 'NEW KEEPER?',
            link: 'SIGN UP',
            onLink: () => Navigator.pushReplacementNamed(context, '/register'),
          ),
        ],
      ),
    );
  }
}

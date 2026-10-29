import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/widgets/widgets.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      statusLabel: '◉ NEW JOURNEY',
      tagline: 'DESERT GUILD REGISTER',
      footer: 'BY JOINING, YOU ACCEPT THE GUILD RULES AND PRIVACY CHARTER.',
      panelWidth: 590,
      brandSize: 38,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHeading(
            eyebrow: 'Guild enrollment',
            title: 'Create Your Adventurer',
            subtitle: 'Carve your name into the keeper ledger and begin your trek across the sunlands.',
          ),
          const SizedBox(height: 18),
          const PixelTextField(
            label: 'Email',
            icon: LucideIcons.mail,
            hint: 'name@domain.com',
          ),
          const SizedBox(height: 14),
          const PixelTextField(
            label: 'Password',
            icon: LucideIcons.lockKeyhole,
            hint: '••••••••••••',
            obscureText: true,
            helper: 'Use 8+ characters.',
          ),
          const SizedBox(height: 14),
          const PixelTextField(
            label: 'Confirm Password',
            icon: LucideIcons.shieldCheck,
            hint: '••••••••••••',
            obscureText: true,
          ),
          const SizedBox(height: 14),
          PixelButton(
            label: 'Sign Up',
            icon: LucideIcons.sprout,
            onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
          ),
          const SizedBox(height: 14),
          LabeledDivider(
            prompt: 'ENLISTED?',
            link: 'LOG IN',
            onLink: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'package:provider/provider.dart';
import '../../state/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context.read<AuthProvider>().signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
    if (success && mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AuthScaffold(
      statusLabel: '◉ NEW JOURNEY',
      tagline: 'DESERT GUILD REGISTER',
      footer: 'BY JOINING, YOU ACCEPT THE GUILD RULES AND PRIVACY CHARTER.',
      panelWidth: 590,
      brandSize: 38,
      child: Form(
        key: _formKey,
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
            PixelTextField(
              label: 'Name',
              icon: LucideIcons.userRound,
              hint: 'Mara Dune',
              controller: _name,
              validator: Validators.name,
              enabled: !auth.loading,
            ),
            const SizedBox(height: 14),
            PixelTextField(
              label: 'Email',
              icon: LucideIcons.mail,
              hint: 'name@domain.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              enabled: !auth.loading,
            ),
            const SizedBox(height: 14),
            PixelTextField(
              label: 'Password',
              icon: LucideIcons.lockKeyhole,
              hint: '••••••••••••',
              obscureText: true,
              helper: 'Use 8+ characters.',
              controller: _password,
              validator: Validators.password,
              enabled: !auth.loading,
            ),
            const SizedBox(height: 14),
            PixelTextField(
              label: 'Confirm Password',
              icon: LucideIcons.shieldCheck,
              hint: '••••••••••••',
              obscureText: true,
              controller: _confirm,
              validator: Validators.confirmPassword(() => _password.text),
              enabled: !auth.loading,
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 14),
              FormMessage(auth.error!),
            ],
            const SizedBox(height: 14),
            PixelButton(
              label: auth.loading ? 'Creating...' : 'Sign Up',
              icon: LucideIcons.sprout,
              loading: auth.loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 14),
            LabeledDivider(
              prompt: 'ENLISTED?',
              link: 'LOG IN',
              onLink: () {
                context.read<AuthProvider>().clearError();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

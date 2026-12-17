import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'package:provider/provider.dart';
import '../../state/auth_provider.dart';
import 'password_recovery_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context
        .read<AuthProvider>()
        .signIn(email: _email.text, password: _password.text);
    if (success && mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AuthScaffold(
      statusLabel: '◉ RETURNING KEEPER',
      tagline: 'PLANT KEEPER GUILD',
      footer: 'GENTLE REMINDERS · HEALTHIER PLANTS · CALMER DAYS',
      child: Form(
        key: _formKey,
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
            PixelTextField(
              label: 'Email',
              icon: LucideIcons.mail,
              hint: 'name@domain.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              enabled: !auth.loading,
            ),
            const SizedBox(height: 17),
            PixelTextField(
              label: 'Password',
              icon: LucideIcons.lockKeyhole,
              hint: '••••••••••••',
              obscureText: true,
              helper: 'Min 8 characters',
              controller: _password,
              validator: Validators.password,
              enabled: !auth.loading,
            ),
            const SizedBox(height: 17),
            Align(
              alignment: Alignment.centerRight,
              child: PixelLink(
                'LOST YOUR MAP?',
                onTap: () => showPasswordRecoveryDialog(context),
              ),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 17),
              FormMessage(auth.error!),
            ],
            const SizedBox(height: 17),
            PixelButton(
              label: auth.loading ? 'Signing In...' : 'Sign In',
              icon: LucideIcons.doorOpen,
              loading: auth.loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 17),
            LabeledDivider(
              prompt: 'NEW KEEPER?',
              link: 'SIGN UP',
              onLink: () {
                context.read<AuthProvider>().clearError();
                Navigator.pushReplacementNamed(context, '/register');
              },
            ),
          ],
        ),
      ),
    );
  }
}

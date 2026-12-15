import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../app/validators.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _store = FlutterSecureStorage();
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _remember = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _store.read(key: 'remember_id').then((v) {
      if (v != null && mounted) _id.text = v;
    });
  }

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await auth.login(_id.text.trim(), _pw.text);
      if (_remember) {
        await _store.write(key: 'remember_id', value: _id.text.trim());
      } else {
        await _store.delete(key: 'remember_id');
      }
      if (!mounted) return;
      final done = auth.user?['onboarded'] == true;
      Navigator.pushNamedAndRemoveUntil(context, done ? Routes.home : Routes.onboarding, (r) => false);
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(children: [
      const ScreenTitle('Welcome Back', 'Login to continue your learning journey'),
      Form(
        key: _form,
        child: Column(children: [
          AppTextField(controller: _id, hint: 'Email or Mobile Number', icon: Icons.person_outline, keyboard: TextInputType.emailAddress, validator: V.identifier),
          AppTextField(
            controller: _pw,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: true,
            textInputAction: TextInputAction.done,
            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
          ),
        ]),
      ),
      Row(children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(value: _remember, activeColor: AppColors.teal, onChanged: (v) => setState(() => _remember = v ?? true)),
        ),
        const SizedBox(width: 8),
        const Text('Remember me', style: TextStyle(fontSize: 13)),
        const Spacer(),
        TextButton(onPressed: () => Navigator.pushNamed(context, Routes.forgot), child: const Text('Forgot Password?', style: TextStyle(fontSize: 13))),
      ]),
      const SizedBox(height: 12),
      PrimaryButton(label: 'Login', loading: _busy, onPressed: _login),
      const SizedBox(height: 16),
      const OrDivider(),
      const SizedBox(height: 16),
      SocialButton(label: 'Continue with Google', icon: Icons.g_mobiledata, iconColor: const Color(0xFFDB4437), onPressed: () => showMsg(context, 'Google sign-in is coming soon')),
      const SizedBox(height: 10),
      SocialButton(label: 'Continue with Apple', icon: Icons.apple, onPressed: () => showMsg(context, 'Apple sign-in is coming soon')),
      const SizedBox(height: 20),
      Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text("Don't have an account?", style: TextStyle(fontSize: 13, color: AppColors.muted)),
          TextButton(onPressed: () => Navigator.pushReplacementNamed(context, Routes.register), child: const Text('Sign Up')),
        ]),
      ),
    ]);
  }
}

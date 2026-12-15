import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../app/validators.dart';
import '../widgets/common.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      await api.post('/auth/register', {'name': _name.text.trim(), 'email': email, 'phone': '+91${_phone.text.trim()}', 'password': _pw.text});
      await auth.login(email, _pw.text); // signs in so the OTP can be tied to this account
      final r = await api.post('/auth/otp/send', {});
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.otp,
          arguments: OtpArgs(resetMode: false, identifier: email, display: '+91 ${_phone.text.trim()}', devCode: (r as Map)['devCode'] as String?));
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(children: [
      const ScreenTitle('Create Your Account', 'Join Weintern and start your learning journey'),
      Form(
        key: _form,
        child: Column(children: [
          AppTextField(controller: _name, hint: 'Full Name', icon: Icons.person_outline, validator: V.name),
          AppTextField(controller: _email, hint: 'Email Address', icon: Icons.mail_outline, keyboard: TextInputType.emailAddress, validator: V.email),
          AppTextField(
            controller: _phone,
            hint: 'Mobile Number',
            icon: Icons.phone_outlined,
            prefixText: '+91 ',
            maxLength: 10,
            keyboard: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: V.phone,
          ),
          AppTextField(controller: _pw, hint: 'Password', icon: Icons.lock_outline, obscure: true, validator: V.password),
          AppTextField(controller: _pw2, hint: 'Confirm Password', icon: Icons.lock_outline, obscure: true, textInputAction: TextInputAction.done, validator: V.matches(_pw)),
        ]),
      ),
      const SizedBox(height: 6),
      PrimaryButton(label: 'Register', loading: _busy, onPressed: _register),
      const SizedBox(height: 14),
      const Center(
        child: Text('By creating an account, you agree to our\nTerms & Conditions and Privacy Policy',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5)),
      ),
      const SizedBox(height: 8),
      Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('Already have an account?', style: TextStyle(fontSize: 13, color: AppColors.muted)),
          TextButton(onPressed: () => Navigator.pushReplacementNamed(context, Routes.login), child: const Text('Login')),
        ]),
      ),
    ]);
  }
}

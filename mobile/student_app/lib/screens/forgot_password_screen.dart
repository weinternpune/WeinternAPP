import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../app/validators.dart';
import '../widgets/common.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final id = _id.text.trim();
      final r = await api.post('/auth/forgot', {'identifier': id});
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.otp, arguments: OtpArgs(resetMode: true, identifier: id, display: id, devCode: (r as Map)['devCode'] as String?));
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(children: [
      const SizedBox(height: 12),
      Center(
        child: Container(
          width: 130,
          height: 130,
          decoration: const BoxDecoration(color: AppColors.tint, shape: BoxShape.circle),
          child: const Icon(Icons.lock_rounded, size: 60, color: AppColors.navy),
        ),
      ),
      const SizedBox(height: 24),
      const ScreenTitle('Forgot Password?', "No worries! Enter your registered email or mobile number and we'll send you instructions to reset your password."),
      Form(
        key: _form,
        child: AppTextField(controller: _id, hint: 'Email or Mobile Number', icon: Icons.lock_outline, keyboard: TextInputType.emailAddress, textInputAction: TextInputAction.done, validator: V.identifier),
      ),
      PrimaryButton(label: 'Send OTP', loading: _busy, onPressed: _send),
      const SizedBox(height: 8),
      Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Login'))),
    ]);
  }
}

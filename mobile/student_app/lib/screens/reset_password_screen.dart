import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../app/validators.dart';
import '../widgets/common.dart';

class ResetArgs {
  const ResetArgs({required this.identifier, required this.code});
  final String identifier;
  final String code;
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.args});
  final ResetArgs args;
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  int _score(String s) {
    var n = 0;
    if (s.length >= 8) n++;
    if (RegExp(r'[a-z]').hasMatch(s) && RegExp(r'[A-Z]').hasMatch(s)) n++;
    if (RegExp(r'\d').hasMatch(s)) n++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(s)) n++;
    return n;
  }

  Future<void> _reset() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await api.post('/auth/reset', {'identifier': widget.args.identifier, 'code': widget.args.code, 'password': _pw.text});
      if (!mounted) return;
      showMsg(context, 'Password updated. Please login.');
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (r) => r.settings.name == Routes.welcome);
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
    const colors = [AppColors.border, AppColors.danger, AppColors.amber, AppColors.teal, Color(0xFF2E9E6B)];
    final int score = _pw.text.isEmpty ? 0 : (_score(_pw.text) < 1 ? 1 : _score(_pw.text));
    return AuthScaffold(children: [
      const ScreenTitle('Reset Your Password', 'Create a new password for your account'),
      Form(
        key: _form,
        child: Column(children: [
          AppTextField(controller: _pw, hint: 'New Password', icon: Icons.lock_outline, obscure: true, onChanged: (_) => setState(() {}), validator: V.password),
          Row(children: [
            for (var i = 1; i <= 4; i++)
              Expanded(child: Container(height: 4, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: i <= score ? colors[score] : AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(width: 6),
            SizedBox(width: 48, child: Text(labels[score], style: TextStyle(fontSize: 11, color: colors[score], fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 16),
          AppTextField(controller: _pw2, hint: 'Confirm New Password', icon: Icons.lock_outline, obscure: true, textInputAction: TextInputAction.done, validator: V.matches(_pw)),
        ]),
      ),
      const SizedBox(height: 10),
      PrimaryButton(label: 'Reset Password', loading: _busy, onPressed: _reset),
      const SizedBox(height: 8),
      Center(child: TextButton(onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.login, (r) => r.settings.name == Routes.welcome), child: const Text('Back to Login'))),
    ]);
  }
}

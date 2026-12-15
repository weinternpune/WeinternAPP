import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../widgets/common.dart';
import 'reset_password_screen.dart';

class OtpArgs {
  const OtpArgs({required this.resetMode, required this.identifier, required this.display, this.devCode});
  final bool resetMode; // false = verify mobile after sign-up, true = forgot-password flow
  final String identifier;
  final String display; // what we show: "+91 98765 43210"
  final String? devCode; // only returned by the backend in development
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.args});
  final OtpArgs args;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secs = 45;
  bool _busy = false;
  String? _dev;

  @override
  void initState() {
    super.initState();
    _dev = widget.args.devCode;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secs = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secs <= 0) {
        t.cancel();
      } else if (mounted) {
        setState(() => _secs--);
      }
    });
  }

  Future<void> _verify() async {
    if (_busy) return;
    if (_code.text.length != 6) {
      showMsg(context, 'Enter the 6-digit code');
      return;
    }
    if (widget.args.resetMode) {
      Navigator.pushNamed(context, Routes.reset, arguments: ResetArgs(identifier: widget.args.identifier, code: _code.text));
      return;
    }
    setState(() => _busy = true);
    try {
      await api.post('/auth/otp/verify', {'code': _code.text});
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.onboarding, (r) => false);
    } catch (e) {
      if (mounted) {
        showMsg(context, e.toString());
        _code.clear();
        setState(() {});
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      final r = widget.args.resetMode ? await api.post('/auth/forgot', {'identifier': widget.args.identifier}) : await api.post('/auth/otp/send', {});
      if (!mounted) return;
      setState(() => _dev = (r as Map)['devCode'] as String?);
      _startTimer();
      showMsg(context, 'A new code has been sent');
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    }
  }

  Widget _boxes() {
    return Stack(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(6, (i) {
          final ch = i < _code.text.length ? _code.text[i] : '';
          final active = i == _code.text.length;
          return Container(
            width: 46,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: active ? AppColors.teal : AppColors.border, width: active ? 1.8 : 1),
            ),
            child: Text(ch, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          );
        }),
      ),
      // Invisible field on top of the boxes: it receives the typing.
      Positioned.fill(
        child: TextField(
          controller: _code,
          focusNode: _focus,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          showCursor: false,
          enableInteractiveSelection: false,
          style: const TextStyle(color: Colors.transparent),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(border: InputBorder.none, counterText: '', fillColor: Colors.transparent),
          onChanged: (_) {
            setState(() {});
            if (_code.text.length == 6) _verify();
          },
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 48),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(children: [
            const SizedBox(height: 12),
            Text(a.resetMode ? 'Enter the code' : 'Verify Your Mobile Number',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(a.resetMode ? 'We have sent a 6-digit OTP to' : 'We have sent a 6-digit OTP to', style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 4),
            Text(a.display, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 28),
            _boxes(),
            if (_dev != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFFFFF4DC), borderRadius: BorderRadius.circular(8)),
                child: Text('Dev mode OTP: $_dev', style: const TextStyle(fontSize: 12)),
              ),
            ],
            const SizedBox(height: 22),
            if (_secs > 0)
              Text('Resend OTP in 00:${_secs.toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.w600))
            else
              TextButton(onPressed: _resend, child: const Text('Resend OTP')),
            const SizedBox(height: 18),
            PrimaryButton(label: a.resetMode ? 'Continue' : 'Verify', loading: _busy, onPressed: _verify),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(a.resetMode ? 'Change email or number' : 'Change Mobile Number')),
          ]),
        ),
      ),
    );
  }
}

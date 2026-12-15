import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/theme.dart';

/// Text logo. Replace with your real logo: Image.asset('assets/logo.png').
class WeinternLogo extends StatelessWidget {
  const WeinternLogo({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      Padding(
        padding: EdgeInsets.only(top: size * 0.3, right: size * 0.5),
        child: Text('Weintern',
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: -1)),
      ),
      Positioned(right: 0, top: 0, child: Icon(Icons.trending_up, size: size * 0.8, color: AppColors.amber)),
    ]);
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: outlined ? AppColors.teal : Colors.white))
        : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600));
    final action = loading ? null : onPressed;
    if (outlined) {
      return OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: const StadiumBorder(),
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.teal, width: 1.4),
        ),
        child: child,
      );
    }
    return FilledButton(
      onPressed: action,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: const StadiumBorder(),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: loading ? AppColors.teal : AppColors.border,
        disabledForegroundColor: Colors.white,
      ),
      child: child,
    );
  }
}

class SocialButton extends StatelessWidget {
  const SocialButton({super.key, required this.label, required this.icon, required this.onPressed, this.iconColor});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: iconColor ?? AppColors.navy, size: 22),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => const Row(children: [
        Expanded(child: Divider(color: AppColors.border)),
        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: TextStyle(color: AppColors.muted, fontSize: 12))),
        Expanded(child: Divider(color: AppColors.border)),
      ]);
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboard,
    this.validator,
    this.prefixText,
    this.maxLength,
    this.onChanged,
    this.inputFormatters,
    this.textInputAction,
  });
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final String? prefixText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hide = widget.obscure;

  OutlineInputBorder _b(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: w));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: widget.controller,
        obscureText: _hide,
        keyboardType: widget.keyboard,
        validator: widget.validator,
        onChanged: widget.onChanged,
        maxLength: widget.maxLength,
        inputFormatters: widget.inputFormatters,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          counterText: '',
          hintText: widget.hint,
          hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
          prefixIcon: Icon(widget.icon, size: 20, color: AppColors.muted),
          prefixText: widget.prefixText,
          suffixIcon: widget.obscure
              ? IconButton(
                  icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: AppColors.muted),
                  onPressed: () => setState(() => _hide = !_hide),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          border: _b(AppColors.border),
          enabledBorder: _b(AppColors.border),
          focusedBorder: _b(AppColors.teal, 1.6),
          errorBorder: _b(AppColors.danger),
          focusedErrorBorder: _b(AppColors.danger, 1.6),
        ),
      ),
    );
  }
}

/// Page frame used by login, register, forgot and reset screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 48),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22, top: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.4)),
        ]),
      );
}

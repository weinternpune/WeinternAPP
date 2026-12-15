import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _page = 0;
  static const _slides = [
    (Icons.menu_book_rounded, 'Learn', 'Courses, live classes and assessments'),
    (Icons.code_rounded, 'Build', 'Projects and a portfolio that proves your skills'),
    (Icons.work_outline_rounded, 'Grow', 'Internships, certificates and careers'),
  ];

  void _soon(String what) => showMsg(context, '$what sign-in is coming soon'); // TODO(prd): Google/Apple sign-in

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(children: [
            const WeinternLogo(size: 38),
            const SizedBox(height: 8),
            const Text('Learn. Build. Grow.', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 6),
            const Text('Your learning & career journey starts here.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
            Expanded(
              child: PageView.builder(
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      width: 150,
                      height: 150,
                      decoration: const BoxDecoration(color: AppColors.tint, shape: BoxShape.circle),
                      child: Icon(s.$1, size: 70, color: AppColors.teal), // TODO: replace with illustration asset
                    ),
                    const SizedBox(height: 18),
                    Text(s.$2, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
                    const SizedBox(height: 6),
                    Text(s.$3, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                  ]);
                },
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(3),
                  width: i == _page ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(color: i == _page ? AppColors.teal : AppColors.border, borderRadius: BorderRadius.circular(4)),
                ),
            ]),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Get Started  →', onPressed: () => Navigator.pushNamed(context, Routes.register)),
            const SizedBox(height: 10),
            PrimaryButton(label: 'Login', outlined: true, onPressed: () => Navigator.pushNamed(context, Routes.login)),
            const SizedBox(height: 12),
            const OrDivider(),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: SocialButton(label: 'Google', icon: Icons.g_mobiledata, iconColor: const Color(0xFFDB4437), onPressed: () => _soon('Google'))),
              const SizedBox(width: 10),
              Expanded(child: SocialButton(label: 'Apple', icon: Icons.apple, onPressed: () => _soon('Apple'))),
            ]),
            const SizedBox(height: 12),
            const Text('By continuing, you agree to our\nTerms & Conditions | Privacy Policy | Support',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5)),
          ]),
        ),
      ),
    );
  }
}

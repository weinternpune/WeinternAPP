import 'package:flutter/material.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../widgets/common.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _fade =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  // Restores a saved login, then decides where to go.
  Future<void> _boot() async {
    await Future.wait([auth.restore(), Future.delayed(const Duration(milliseconds: 1800))]);
    if (!mounted) return;
    final u = auth.user;
    final next = u == null ? Routes.welcome : (u['onboarded'] == true ? Routes.home : Routes.onboarding);
    Navigator.pushReplacementNamed(context, next);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, AppColors.tint]),
        ),
        child: SafeArea(
          child: Column(children: [
            const Spacer(flex: 3),
            FadeTransition(
              opacity: _fade,
              child: const Column(children: [
                WeinternLogo(size: 52),
                SizedBox(height: 8),
                Text('Learn. Build. Grow.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
                SizedBox(height: 28),
                Text('Your learning & career\njourney starts here.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.4)),
              ]),
            ),
            const Spacer(flex: 3),
            const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.teal)),
            const SizedBox(height: 28),
            const Text('Version 1.0', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}

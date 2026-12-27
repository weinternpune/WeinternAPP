import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'screens_onboarding.dart';
import 'services.dart';
import 'shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  auth.restore(); // bring back a saved login
  runApp(const MentorApp());
}

class MentorApp extends StatefulWidget {
  const MentorApp({super.key});
  @override
  State<MentorApp> createState() => _MentorAppState();
}

class _MentorAppState extends State<MentorApp> {
  bool _splash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  /// Splash -> sign in -> onboarding / verification -> dashboard, depending on the mentor's status.
  Widget _home() {
    if (_splash || auth.loading) return const MentorSplash();
    if (!auth.signedIn) return const LoginOtpScreen();
    switch (auth.user?['mentorStatus']) {
      case 'APPROVED':
        return const MentorShell();
      case 'UNDER_REVIEW':
        return const UnderReviewScreen();
      default:
        return const ProfileSetupScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([auth, locale]),
      builder: (context, _) => MaterialApp(
        title: 'WeIntern Mentor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: M.teal, scaffoldBackgroundColor: M.bg),
        home: _home(),
      ),
    );
  }
}

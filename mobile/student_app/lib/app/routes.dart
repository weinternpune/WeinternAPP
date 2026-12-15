import 'package:flutter/material.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/home_shell.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/otp_screen.dart';
import '../screens/register_screen.dart';
import '../screens/reset_password_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';

class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const otp = '/otp';
  static const forgot = '/forgot';
  static const reset = '/reset';
  static const onboarding = '/onboarding';
  static const home = '/home';

  static Route<dynamic> generate(RouteSettings s) {
    Widget page;
    switch (s.name) {
      case welcome:
        page = const WelcomeScreen();
        break;
      case login:
        page = const LoginScreen();
        break;
      case register:
        page = const RegisterScreen();
        break;
      case otp:
        page = OtpScreen(args: s.arguments as OtpArgs);
        break;
      case forgot:
        page = const ForgotPasswordScreen();
        break;
      case reset:
        page = ResetPasswordScreen(args: s.arguments as ResetArgs);
        break;
      case onboarding:
        page = const OnboardingScreen();
        break;
      case home:
        page = const HomeShell();
        break;
      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}

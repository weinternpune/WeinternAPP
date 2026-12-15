import 'package:flutter/material.dart';
import 'app/routes.dart';
import 'app/services.dart';
import 'app/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeinternApp());
}

class WeinternApp extends StatelessWidget {
  const WeinternApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locale,
      builder: (context, _) => MaterialApp(
        title: 'WeIntern',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        initialRoute: Routes.splash,
        onGenerateRoute: Routes.generate,
      ),
    );
  }
}

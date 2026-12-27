import 'package:weintern_core/weintern_core.dart';

// Android emulator reaches your laptop at 10.0.2.2.
// iOS simulator:  flutter run --dart-define=API_URL=http://localhost:4000
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:4000');

final ApiClient api = ApiClient(baseUrl: apiUrl, audience: 'mentor');
final AuthController auth = AuthController(api);
final LocaleController locale = LocaleController();

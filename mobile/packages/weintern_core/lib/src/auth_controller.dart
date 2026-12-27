import 'package:flutter/foundation.dart';
import 'api_client.dart';

class AuthController extends ChangeNotifier {
  AuthController(this.api);
  final ApiClient api;
  Map<String, dynamic>? user;
  bool loading = true;
  bool get signedIn => user != null;

  /// Restores a saved session on app start.
  Future<void> restore() async {
    try {
      user = await api.me();
    } catch (_) {
      user = null;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    user = await api.login(email.trim(), password);
    notifyListeners();
  }

  void setSession(Map<String, dynamic> u) {
    user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    await api.clearToken();
    user = null;
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

const _strings = <String, Map<String, String>>{
  'en': {
    'home': 'Home', 'learn': 'Learn', 'classes': 'Classes', 'career': 'Career', 'profile': 'Profile',
    'courses': 'My courses', 'tasks': 'Tasks', 'signin': 'Sign in', 'email': 'Email', 'password': 'Password',
    'enroll': 'Enroll', 'apply': 'Apply', 'approve': 'Approve', 'logout': 'Log out', 'free': 'Free',
    'empty': 'Nothing here yet', 'retry': 'Try again', 'switchLang': 'हिंदी में बदलें',
    'explore': 'Explore courses', 'pending': 'Pending reviews',
  },
  'hi': {
    'home': 'होम', 'learn': 'सीखें', 'classes': 'क्लास', 'career': 'करियर', 'profile': 'प्रोफ़ाइल',
    'courses': 'मेरे कोर्स', 'tasks': 'काम', 'signin': 'साइन इन', 'email': 'ईमेल', 'password': 'पासवर्ड',
    'enroll': 'एनरोल करें', 'apply': 'आवेदन करें', 'approve': 'अप्रूव करें', 'logout': 'लॉग आउट', 'free': 'फ़्री',
    'empty': 'अभी कुछ नहीं है', 'retry': 'फिर कोशिश करें', 'switchLang': 'Switch to English',
    'explore': 'कोर्स खोजें', 'pending': 'बाकी रिव्यू',
  },
};

class LocaleController extends ChangeNotifier {
  String lang = 'en'; // TODO(prd): persist and sync to user.language
  String t(String key) => _strings[lang]![key] ?? _strings['en']![key] ?? key;
  void toggle() {
    lang = lang == 'en' ? 'hi' : 'en';
    notifyListeners();
  }
}

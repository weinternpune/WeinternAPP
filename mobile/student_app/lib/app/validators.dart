import 'package:flutter/material.dart';

class V {
  static String? name(String? v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null;

  static String? email(String? v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email address';

  static String? phone(String? v) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid 10-digit mobile number';

  static String? identifier(String? v) =>
      (v == null || v.trim().length < 3) ? 'Enter your email or mobile number' : null;

  static String? password(String? v) {
    final s = v ?? '';
    if (s.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(s) || !RegExp(r'\d').hasMatch(s)) return 'Use both letters and numbers';
    return null;
  }

  static String? Function(String?) matches(TextEditingController other) =>
      (v) => v == other.text ? null : 'Passwords do not match';
}

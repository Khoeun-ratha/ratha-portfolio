import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore: messages/{id} - written by the contact form (create only).
class ContactMessage {
  const ContactMessage({
    required this.name,
    required this.email,
    required this.message,
  });

  final String name;
  final String email;
  final String message;

  /// Limits enforced by the Step 8 rule (size() < N), so max = N - 1.
  static const maxName = 99;
  static const maxEmail = 199;
  static const maxMessage = 1999;
  static const minMessage = 10;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Error text, or null when valid. Shared by the form and tests.
  static String? validateName(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Please enter your name';
    if (s.length > maxName) return 'Name is too long';
    return null;
  }

  static String? validateEmail(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Please enter your email';
    if (s.length > maxEmail || !_emailPattern.hasMatch(s)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validateMessage(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Please write a message';
    if (s.length < minMessage) return 'A little more detail, please';
    if (s.length > maxMessage) return 'Message is too long';
    return null;
  }

  /// Keys must match the Step 8 security rule:
  /// name, email, message, createdAt - nothing else.
  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'message': message,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

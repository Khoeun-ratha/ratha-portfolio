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

  /// Keys must match the Step 8 security rule:
  /// name, email, message, createdAt - nothing else.
  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

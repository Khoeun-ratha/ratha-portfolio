import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Where the sections get their content from.
/// FirestoreService is the real one; tests use a fake.
abstract class PortfolioRepository {
  /// Null when profile/main does not exist yet.
  Future<Profile?> profile();
  Future<List<Skill>> skills();
  Future<List<Project>> projects();
  Future<List<Experience>> experience();

  /// Save a contact-form message (messages/{auto-id}). Throws on failure.
  Future<void> sendMessage(ContactMessage message);

  /// Forget cached results so the next call reads again (used by "Retry").
  void refresh();

  /// True while any section is showing sample content (debug builds only).
  ValueListenable<bool> get usingSample;
}

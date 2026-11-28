import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/sample_content.dart';
import '../models/models.dart';
import 'portfolio_repository.dart';

/// True in debug, or when built with --dart-define=SAMPLE_CONTENT=true.
const sampleAllowed = kDebugMode || bool.fromEnvironment('SAMPLE_CONTENT');

/// Reads portfolio content from Firestore (STEP 5 collections).
///
/// Each collection is read once per visit and cached, so sections that
/// share data (hero, about, contact, footer all use the profile) cost a
/// single read.
///
/// In DEBUG builds only (or with --dart-define=SAMPLE_CONTENT=true for a
/// local preview build): if Firestore is empty or blocked (rules not
/// deployed yet), sample content is shown instead and [usingSample]
/// turns true so the page can show a banner. Normal release builds always
/// show the real result, including errors.
class FirestoreService implements PortfolioRepository {
  FirestoreService({FirebaseFirestore? db, this.allowSample = sampleAllowed})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final bool allowSample;
  final _cache = <String, Future<Object?>>{};
  final _sample = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get usingSample => _sample;

  @override
  void refresh() {
    _cache.clear();
    _sample.value = false;
  }

  Future<T> _cached<T>(String key, Future<T> Function() read) =>
      _cache.putIfAbsent(key, read) as Future<T>;

  Future<T> _withSample<T>(
    Future<T> Function() read,
    T sample,
    bool Function(T) isEmpty,
  ) async {
    if (!allowSample) return read();
    try {
      final value = await read();
      if (!isEmpty(value)) return value;
      debugPrint('[portfolio] Firestore empty - showing sample content');
    } catch (e) {
      debugPrint('[portfolio] Firestore read failed ($e) - showing sample');
    }
    _sample.value = true;
    return sample;
  }

  Future<List<T>> _ordered<T>(
    String collection,
    T Function(String id, Map<String, dynamic> data) fromMap,
  ) async {
    final snap = await _db.collection(collection).orderBy('order').get();
    return [for (final d in snap.docs) fromMap(d.id, d.data())];
  }

  /// Never falls back to sample: a failed send must show as failed.
  @override
  Future<void> sendMessage(ContactMessage message) async {
    await _db
        .collection('messages')
        .add(message.toMap())
        .timeout(const Duration(seconds: 15));
  }

  @override
  Future<Profile?> profile() => _cached(
    'profile',
    () => _withSample<Profile?>(
      () async {
        final doc = await _db.doc('profile/main').get();
        final data = doc.data();
        return data == null ? null : Profile.fromMap(data);
      },
      SampleContent.profile,
      (p) => p == null,
    ),
  );

  @override
  Future<List<Skill>> skills() => _cached(
    'skills',
    () => _withSample(
      () => _ordered('skills', Skill.fromMap),
      SampleContent.skills,
      (l) => l.isEmpty,
    ),
  );

  @override
  Future<List<Project>> projects() => _cached(
    'projects',
    () => _withSample(
      () => _ordered('projects', Project.fromMap),
      SampleContent.projects,
      (l) => l.isEmpty,
    ),
  );

  @override
  Future<List<Experience>> experience() => _cached(
    'experience',
    () => _withSample(
      () => _ordered('experience', Experience.fromMap),
      SampleContent.experience,
      (l) => l.isEmpty,
    ),
  );
}

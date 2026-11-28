import 'package:flutter/foundation.dart';
import 'package:portfolio/data/sample_content.dart';
import 'package:portfolio/models/models.dart';
import 'package:portfolio/services/portfolio_repository.dart';

class FakeRepo implements PortfolioRepository {
  FakeRepo({
    this.fail = false,
    this.sendFails = false,
    this.noExperience = false,
  });
  final bool fail;
  final bool noExperience;
  final bool sendFails;
  final sent = <ContactMessage>[];

  @override
  Future<void> sendMessage(ContactMessage m) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (sendFails) throw Exception('permission-denied');
    sent.add(m);
  }

  Future<T> _r<T>(T v) => fail ? Future.error('offline') : Future.value(v);

  @override
  Future<Profile?> profile() => _r(SampleContent.profile);
  @override
  Future<List<Skill>> skills() => _r(SampleContent.skills);
  @override
  Future<List<Project>> projects() => _r(SampleContent.projects);
  @override
  Future<List<Experience>> experience() =>
      _r(noExperience ? const <Experience>[] : SampleContent.experience);
  @override
  void refresh() {}
  @override
  ValueListenable<bool> get usingSample => ValueNotifier(false);
}

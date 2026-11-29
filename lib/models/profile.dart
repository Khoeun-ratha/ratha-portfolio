/// Firestore: profile/main (one document).
class Profile {
  const Profile({
    required this.name,
    required this.title,
    required this.headline,
    required this.about,
    required this.photoUrl,
    required this.cvUrl,
    required this.email,
    required this.linkedin,
    required this.github,
    this.telegram = '',
    this.facebook = '',
    this.phone = '',
    this.location = '',
    this.availability = '',
    this.focus = const [],
    this.stats = const [],
    this.facts = const [],
  });

  final String name;

  /// Comma separated roles, typed one after another in the hero.
  final String title;
  final String headline;
  final String about;

  /// Asset path (assets/images/...) or full https URL.
  final String photoUrl;

  /// Web path (/files/cv.pdf) or full https URL. Empty hides the button.
  final String cvUrl;
  final String email;
  final String linkedin;
  final String github;

  /// Telegram username ("@name") or t.me link.
  final String telegram;
  final String facebook;

  /// Public phone in international form, e.g. "+855 87 407 079".
  final String phone;

  /// e.g. "Phnom Penh, Cambodia" (city level only, never a street).
  final String location;

  /// e.g. "Open to new opportunities". Empty hides the pill.
  final String availability;

  /// Core stack shown as floating badges around the hero photo.
  final List<String> focus;

  /// Key numbers under the hero, e.g. {value: "5+", label: "Live products"}.
  final List<Stat> stats;

  /// "At a glance" rows in About, e.g. {icon: "work", label: "Role", ...}.
  final List<Fact> facts;

  static List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) f) => [
    for (final e in (v as List?) ?? const [])
      if (e is Map) f(Map<String, dynamic>.from(e)),
  ];

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    name: m['name'] as String? ?? '',
    title: m['title'] as String? ?? '',
    headline: m['headline'] as String? ?? '',
    about: m['about'] as String? ?? '',
    photoUrl: m['photoUrl'] as String? ?? '',
    cvUrl: m['cvUrl'] as String? ?? '',
    email: m['email'] as String? ?? '',
    linkedin: m['linkedin'] as String? ?? '',
    github: m['github'] as String? ?? '',
    telegram: m['telegram'] as String? ?? '',
    facebook: m['facebook'] as String? ?? '',
    phone: m['phone'] as String? ?? '',
    location: m['location'] as String? ?? '',
    availability: m['availability'] as String? ?? '',
    focus: List<String>.from((m['focus'] as List?) ?? const []),
    stats: _list(m['stats'], Stat.fromMap),
    facts: _list(m['facts'], Fact.fromMap),
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'title': title,
    'headline': headline,
    'about': about,
    'photoUrl': photoUrl,
    'cvUrl': cvUrl,
    'email': email,
    'linkedin': linkedin,
    'github': github,
    'telegram': telegram,
    'facebook': facebook,
    'phone': phone,
    'location': location,
    'availability': availability,
    'focus': focus,
    'stats': [for (final s in stats) s.toMap()],
    'facts': [for (final f in facts) f.toMap()],
  };
}

/// A headline number: "5+" / "Live products".
class Stat {
  const Stat({required this.value, required this.label});

  final String value;
  final String label;

  factory Stat.fromMap(Map<String, dynamic> m) => Stat(
    value: m['value']?.toString() ?? '',
    label: m['label'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {'value': value, 'label': label};
}

/// One "At a glance" row. [icon] is a key: work, company, location,
/// school, language, code, available.
class Fact {
  const Fact({required this.label, required this.value, this.icon = ''});

  final String label;
  final String value;
  final String icon;

  factory Fact.fromMap(Map<String, dynamic> m) => Fact(
    label: m['label'] as String? ?? '',
    value: m['value'] as String? ?? '',
    icon: m['icon'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'label': label,
    'value': value,
    'icon': icon,
  };
}

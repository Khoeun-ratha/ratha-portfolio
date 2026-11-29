/// Firestore: projects/{id}
class Project {
  const Project({
    required this.id,
    required this.title,
    required this.summary,
    required this.description,
    required this.techStack,
    required this.imageUrl,
    required this.liveUrl,
    required this.githubUrl,
    required this.order,
    required this.featured,
    this.logoUrl = '',
    this.logoIcon = '',
    this.logoWide = false,
    this.colors = const [],
    this.category = '',
    this.mobileTech = const [],
    this.appStoreUrl = '',
    this.playStoreUrl = '',
  });

  final String id;
  final String title;

  /// One line shown on the card.
  final String summary;

  /// Problem, what I did, result.
  final String description;
  final List<String> techStack;

  /// Screenshot: asset path (assets/images/projects/x.png) or https URL.
  /// Shown in the details dialog (and on the card if there is no cover).
  final String imageUrl;
  final String liveUrl;
  final String githubUrl;
  final int order;
  final bool featured;

  /// Product logo for the branded card cover (asset path or https URL).
  final String logoUrl;

  /// Designed mark when there is no usable logo: shield, leaf, bag, book,
  /// globe, chart, phone, code.
  final String logoIcon;

  /// Logo is a wide wordmark (gets a wider tile).
  final bool logoWide;

  /// Cover gradient, 1-3 hex colors like "#1E3A8A".
  final List<String> colors;

  /// Small label on the cover, e.g. "Government", "E-commerce".
  final String category;

  /// Stack of the mobile app, e.g. ["Flutter", "Dart"]. [techStack] is
  /// the web stack.
  final List<String> mobileTech;

  /// Published mobile app links (empty = not shown).
  final String appStoreUrl;
  final String playStoreUrl;

  bool get hasWeb => liveUrl.trim().isNotEmpty;

  bool get hasMobile =>
      mobileTech.isNotEmpty ||
      appStoreUrl.trim().isNotEmpty ||
      playStoreUrl.trim().isNotEmpty;

  /// Platform labels for the card: Web, Android, iOS.
  List<String> get platforms => [
    if (hasWeb) 'Web',
    if (playStoreUrl.trim().isNotEmpty) 'Android',
    if (appStoreUrl.trim().isNotEmpty) 'iOS',
    if (hasMobile && playStoreUrl.trim().isEmpty && appStoreUrl.trim().isEmpty)
      'Mobile',
  ];

  /// Mobile stack first (it's the differentiator), then web, no repeats.
  List<String> get allTech => [
    for (final t in [...mobileTech, ...techStack])
      if (t.trim().isNotEmpty) t,
  ].fold<List<String>>([], (acc, t) => acc.contains(t) ? acc : [...acc, t]);

  /// True when the card should show the branded cover instead of the
  /// screenshot.
  bool get hasCover =>
      logoUrl.isNotEmpty || logoIcon.isNotEmpty || colors.isNotEmpty;

  factory Project.fromMap(String id, Map<String, dynamic> m) => Project(
    id: id,
    title: m['title'] as String? ?? '',
    summary: m['summary'] as String? ?? '',
    description: m['description'] as String? ?? '',
    techStack: List<String>.from(m['techStack'] as List? ?? const []),
    imageUrl: m['imageUrl'] as String? ?? '',
    liveUrl: m['liveUrl'] as String? ?? '',
    githubUrl: m['githubUrl'] as String? ?? '',
    order: (m['order'] as num?)?.toInt() ?? 0,
    featured: m['featured'] as bool? ?? false,
    logoUrl: m['logoUrl'] as String? ?? '',
    logoIcon: m['logoIcon'] as String? ?? '',
    logoWide: m['logoWide'] as bool? ?? false,
    colors: [for (final c in (m['colors'] as List?) ?? const []) c.toString()],
    category: m['category'] as String? ?? '',
    mobileTech: List<String>.from(m['mobileTech'] as List? ?? const []),
    appStoreUrl: m['appStoreUrl'] as String? ?? '',
    playStoreUrl: m['playStoreUrl'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'summary': summary,
    'description': description,
    'techStack': techStack,
    'imageUrl': imageUrl,
    'liveUrl': liveUrl,
    'githubUrl': githubUrl,
    'order': order,
    'featured': featured,
    'logoUrl': logoUrl,
    'logoIcon': logoIcon,
    'logoWide': logoWide,
    'colors': colors,
    'category': category,
    'mobileTech': mobileTech,
    'appStoreUrl': appStoreUrl,
    'playStoreUrl': playStoreUrl,
  };
}

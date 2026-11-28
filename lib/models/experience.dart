/// Firestore: experience/{id}
/// Dates are strings "YYYY-MM" or "YYYY" (easy to type in the console).
/// endDate empty = "Present".
class Experience {
  const Experience({
    required this.id,
    required this.role,
    required this.company,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.order,
    this.type = 'work',
    this.location = '',
    this.highlights = const [],
    this.tech = const [],
    this.projects = const [],
  });

  final String id;
  final String role;
  final String company;
  final String startDate;
  final String endDate;

  /// Short summary paragraph (optional when [highlights] are given).
  final String description;
  final int order;

  /// "work" or "education" (changes the timeline icon).
  final String type;
  final String location;

  /// Bullet points: responsibilities and achievements.
  final List<String> highlights;

  /// Technologies used in this role.
  final List<String> tech;

  /// Products / projects worked on in this role.
  final List<String> projects;

  bool get isCurrent => endDate.isEmpty;
  bool get isEducation => type == 'education';

  static List<String> _strings(Object? v) => [
    for (final e in (v as List?) ?? const []) e.toString(),
  ];

  factory Experience.fromMap(String id, Map<String, dynamic> m) => Experience(
    id: id,
    role: m['role'] as String? ?? '',
    company: m['company'] as String? ?? '',
    startDate: m['startDate']?.toString() ?? '',
    endDate: m['endDate']?.toString() ?? '',
    description: m['description'] as String? ?? '',
    order: (m['order'] as num?)?.toInt() ?? 0,
    type: m['type'] as String? ?? 'work',
    location: m['location'] as String? ?? '',
    highlights: _strings(m['highlights']),
    tech: _strings(m['tech']),
    projects: _strings(m['projects']),
  );

  Map<String, dynamic> toMap() => {
    'role': role,
    'company': company,
    'startDate': startDate,
    'endDate': endDate,
    'description': description,
    'order': order,
    'type': type,
    'location': location,
    'highlights': highlights,
    'tech': tech,
    'projects': projects,
  };
}

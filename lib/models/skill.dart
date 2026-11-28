/// Firestore: skills/{id}
class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.order,
  });

  final String id;
  final String name;

  /// e.g. "Languages", "Frameworks", "Tools"
  final String category;
  final int order;

  factory Skill.fromMap(String id, Map<String, dynamic> m) => Skill(
        id: id,
        name: m['name'] as String? ?? '',
        category: m['category'] as String? ?? 'Other',
        order: (m['order'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'order': order,
      };
}

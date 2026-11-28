/// Firestore: experience/{id}
/// Dates are strings "YYYY-MM" (easy to type in the console).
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
  });

  final String id;
  final String role;
  final String company;
  final String startDate;
  final String endDate;
  final String description;
  final int order;

  bool get isCurrent => endDate.isEmpty;

  factory Experience.fromMap(String id, Map<String, dynamic> m) => Experience(
        id: id,
        role: m['role'] as String? ?? '',
        company: m['company'] as String? ?? '',
        startDate: m['startDate'] as String? ?? '',
        endDate: m['endDate'] as String? ?? '',
        description: m['description'] as String? ?? '',
        order: (m['order'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'role': role,
        'company': company,
        'startDate': startDate,
        'endDate': endDate,
        'description': description,
        'order': order,
      };
}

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
  });

  final String id;
  final String title;

  /// One line shown on the card.
  final String summary;

  /// Problem, what I did, result.
  final String description;
  final List<String> techStack;

  /// Asset path (assets/images/projects/x.png) or full https URL.
  final String imageUrl;
  final String liveUrl;
  final String githubUrl;
  final int order;
  final bool featured;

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
      };
}

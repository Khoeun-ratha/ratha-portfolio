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
  });

  final String name;
  final String title;
  final String headline;
  final String about;

  /// Asset path (assets/images/profile.jpg) or full https URL.
  final String photoUrl;

  /// Web path (/files/cv.pdf) or full https URL.
  final String cvUrl;
  final String email;
  final String linkedin;
  final String github;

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
      };
}

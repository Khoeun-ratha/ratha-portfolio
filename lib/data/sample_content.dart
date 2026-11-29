import '../models/models.dart';

/// SAMPLE content shown in debug builds while Firestore is empty or
/// locked. Never shown in release builds. Your real content goes in
/// Firestore (see content/content.json).
abstract final class SampleContent {
  static const profile = Profile(
    name: 'Your Name',
    title: 'Flutter Developer, UI Designer, Firebase Builder',
    headline: 'I build fast, clean apps for web and mobile.',
    about:
        'Sample text: replace this in Firestore (profile/main -> about). '
        'Write 3-5 sentences about who you are, what you build, what you '
        'are good at, and what kind of work you are looking for.',
    photoUrl: 'assets/images/profile-2026.jpg',
    cvUrl: '/files/cv.pdf',
    email: 'you@example.com',
    linkedin: 'https://www.linkedin.com/',
    github: 'https://github.com/',
    telegram: '@telegram',
    facebook: 'https://www.facebook.com/',
    phone: '+855 12 345 678',
    location: 'Your City, Country',
    availability: 'Open to new opportunities',
    focus: ['Flutter', 'Angular', 'Vue', 'Laravel'],
    stats: [
      Stat(value: '5+', label: 'Live production projects'),
      Stat(value: '30+', label: 'Languages, frameworks & tools'),
      Stat(value: 'BSc', label: 'Computer Science'),
    ],
    facts: [
      Fact(icon: 'work', label: 'Role', value: 'Software Developer'),
      Fact(icon: 'location', label: 'Based in', value: 'Your City'),
      Fact(icon: 'language', label: 'Languages', value: 'Khmer, English'),
    ],
  );

  static const skills = [
    Skill(id: 'dart', name: 'Dart', category: 'Languages', order: 1),
    Skill(id: 'js', name: 'JavaScript', category: 'Languages', order: 2),
    Skill(id: 'sql', name: 'SQL', category: 'Languages', order: 3),
    Skill(id: 'flutter', name: 'Flutter', category: 'Frameworks', order: 4),
    Skill(id: 'react', name: 'React', category: 'Frameworks', order: 5),
    Skill(id: 'firebase', name: 'Firebase', category: 'Tools', order: 6),
    Skill(id: 'git', name: 'Git', category: 'Tools', order: 7),
    Skill(id: 'figma', name: 'Figma', category: 'Tools', order: 8),
  ];

  static const projects = [
    Project(
      id: 'sample-1',
      title: 'Sample project one',
      summary: 'One line that says what it is and who it helps.',
      description:
          'Problem: what was hard. What I did: the key work. '
          'Result: a number or outcome.',
      techStack: ['Flutter', 'Firebase'],
      mobileTech: ['Flutter', 'Dart'],
      appStoreUrl: 'https://apps.apple.com/',
      playStoreUrl: 'https://play.google.com/store/apps',
      imageUrl: '',
      liveUrl: 'https://example.com/',
      githubUrl: '',
      order: 1,
      featured: true,
    ),
    Project(
      id: 'sample-2',
      title: 'Sample project two',
      summary: 'Another short card summary.',
      description: 'Problem -> what I did -> result.',
      techStack: ['Dart', 'REST API'],
      imageUrl: '',
      liveUrl: '',
      githubUrl: '',
      order: 2,
      featured: false,
    ),
    Project(
      id: 'sample-3',
      title: 'Sample project three',
      summary: 'Keep it to one line.',
      description: 'Problem -> what I did -> result.',
      techStack: ['Flutter', 'Figma'],
      imageUrl: '',
      liveUrl: '',
      githubUrl: '',
      order: 3,
      featured: false,
    ),
  ];

  static const experience = [
    Experience(
      id: 'sample-exp-1',
      role: 'Sample role',
      company: 'Sample company',
      startDate: '2024-01',
      endDate: '',
      description: 'What you did and what changed because of it.',
      order: 1,
      location: 'Your City',
      highlights: [
        'Mobile: built cross-platform apps with Flutter.',
        'Backend & APIs: designed RESTful services.',
      ],
      projects: ['Sample product'],
      tech: ['Flutter', 'Dart'],
    ),
    Experience(
      id: 'sample-exp-2',
      role: 'Sample degree',
      company: 'Sample university',
      startDate: '2020-09',
      endDate: '2024-06',
      description: 'Main subjects or achievements.',
      order: 2,
      type: 'education',
    ),
  ];
}

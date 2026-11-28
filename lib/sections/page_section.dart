/// The one-page sections, in scroll order. Nav links are built from this.
enum PageSection {
  home('Home'),
  about('About'),
  skills('Skills'),
  projects('Projects'),
  experience('Experience'),
  contact('Contact');

  const PageSection(this.label);
  final String label;
}

/// Height of the floating nav bar; the hero pads its top by this much.
const kNavHeight = 72.0;

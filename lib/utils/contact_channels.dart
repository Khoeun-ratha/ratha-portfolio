import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/tech_icon.dart';

/// One way to reach me: logo, brand color, label, text to show, link.
class ContactChannel {
  const ContactChannel({
    required this.icon,
    required this.brand,
    required this.label,
    required this.display,
    required this.url,
    required this.subtitle,
    required this.action,
  });

  final IconData icon;

  /// Brand color, or null to use the theme primary.
  final Color? brand;
  final String label;
  final String display;
  final String url;

  /// Short line under the name, e.g. "Chat with me directly".
  final String subtitle;

  /// Verb on the action pill, e.g. "Message".
  final String action;

  /// "https://www.linkedin.com/in/x/" -> "linkedin.com/in/x"
  static String pretty(String v) => v
      .trim()
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'^(www|web|m)\.'), '')
      .replaceFirst(RegExp(r'/$'), '');

  /// "@name", "name" or "https://t.me/name" -> "name".
  static String telegramUser(String v) =>
      pretty(v)
          .replaceFirst(RegExp(r'^(t\.me|telegram\.me)/'), '')
          .replaceFirst('@', '');

  /// "+855 87 407 079" -> "tel:+85587407079".
  static String telUrl(String phone) =>
      'tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}';

  /// Channels that have a value, in display order.
  static List<ContactChannel> of(Profile p) {
    final tg = telegramUser(p.telegram);
    return [
      if (p.phone.trim().isNotEmpty)
        ContactChannel(
          icon: Icons.phone_rounded,
          brand: null,
          label: 'Phone',
          display: p.phone.trim(),
          url: telUrl(p.phone),
          subtitle: p.phone.trim(),
          action: 'Call',
        ),
      if (tg.isNotEmpty)
        ContactChannel(
          icon: TechLogos.telegram,
          brand: TechColors.telegram,
          label: 'Telegram',
          display: '@$tg',
          url: 'https://t.me/$tg',
          subtitle: 'Chat with me directly',
          action: 'Message',
        ),
      if (p.email.trim().isNotEmpty)
        ContactChannel(
          icon: Icons.mail_outline_rounded,
          brand: null,
          label: 'Email',
          display: p.email.trim(),
          url: p.email.trim(),
          subtitle: 'Write me an email',
          action: 'Email',
        ),
      if (p.linkedin.trim().isNotEmpty)
        ContactChannel(
          icon: TechLogos.linkedin,
          brand: TechColors.linkedin,
          label: 'LinkedIn',
          display: pretty(p.linkedin),
          url: p.linkedin.trim(),
          subtitle: 'Professional profile',
          action: 'Connect',
        ),
      if (p.facebook.trim().isNotEmpty)
        ContactChannel(
          icon: TechLogos.facebook,
          brand: TechColors.facebook,
          label: 'Facebook',
          display: pretty(p.facebook),
          url: p.facebook.trim(),
          subtitle: 'Follow my updates',
          action: 'Follow',
        ),
      if (p.github.trim().isNotEmpty)
        ContactChannel(
          icon: TechLogos.github,
          brand: TechColors.github,
          label: 'GitHub',
          display: pretty(p.github),
          url: p.github.trim(),
          subtitle: 'Code and repositories',
          action: 'View',
        ),
    ];
  }

  /// Color to draw the logo with on [surface]: the brand color, nudged
  /// until it is visible (primary for generic icons).
  Color colorOn(Color surface, Color text, Color primary) =>
      TechIcon(icon, brand).colorOn(surface, text, primary);
}

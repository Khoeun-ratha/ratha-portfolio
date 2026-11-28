import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Turn a stored link into a launchable Uri.
///   "you@x.com"       -> mailto:you@x.com
///   "/files/cv.pdf"   -> same site (`https://<site>/files/cv.pdf` on web)
///   "https://..."     -> as is
/// Returns null for empty or unusable values.
Uri? linkUri(String raw) {
  final value = raw.trim();
  if (value.isEmpty || value.startsWith('TODO')) return null;
  if (!value.contains(':') && value.contains('@') && !value.contains('/')) {
    return Uri(scheme: 'mailto', path: value);
  }
  final uri = Uri.tryParse(value);
  if (uri == null) return null;
  if (uri.hasScheme) return uri;
  return kIsWeb ? Uri.base.resolveUri(uri) : null;
}

/// Open in a new tab (web) or the browser / mail app (mobile).
Future<void> openLink(String raw) async {
  final uri = linkUri(raw);
  if (uri == null) return;
  await launchUrl(uri, webOnlyWindowName: '_blank');
}

/// "2024-01" -> "Jan 2024"; "" -> "Present".
String formatMonth(String yyyyMm) {
  if (yyyyMm.trim().isEmpty) return 'Present';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final parts = yyyyMm.split('-');
  final year = parts.first;
  final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (m == null || m < 1 || m > 12) return year;
  return '${months[m - 1]} $year';
}

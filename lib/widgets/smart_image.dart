import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Shows an asset path ("assets/...") or a network URL ("https://...").
/// Falls back to [placeholder] when empty or the file is missing.
class SmartImage extends StatelessWidget {
  const SmartImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.semanticLabel,
  });

  final String source;
  final BoxFit fit;
  final Widget? placeholder;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ?? const _DefaultPlaceholder();
    final src = source.trim();
    if (src.isEmpty || src.startsWith('TODO')) return fallback;

    Widget onError(BuildContext _, Object _, StackTrace? _) => fallback;

    if (src.startsWith('http')) {
      return Image.network(
        src,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: onError,
        frameBuilder: _fadeIn,
      );
    }
    return Image.asset(
      src,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: onError,
      frameBuilder: _fadeIn,
    );
  }

  static Widget _fadeIn(
    BuildContext context,
    Widget child,
    int? frame,
    bool syncLoaded,
  ) {
    if (syncLoaded) return child;
    return AnimatedOpacity(
      opacity: frame == null ? 0 : 1,
      duration: AppMotion.entrance,
      curve: AppMotion.entranceCurve,
      child: child,
    );
  }
}

class _DefaultPlaceholder extends StatelessWidget {
  const _DefaultPlaceholder();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      color: p.surfaceVariant,
      alignment: Alignment.center,
      child: Icon(Icons.image_outlined, color: p.textSecondary, size: 40),
    );
  }
}

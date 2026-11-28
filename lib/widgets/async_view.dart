import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/theme.dart';

/// Loading (shimmer skeleton) -> data, or an error box with Retry.
/// Use for every Firestore read.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.load,
    required this.builder,
    required this.loading,
    this.onRetry,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final WidgetBuilder loading;

  /// Called before reloading (e.g. repository.refresh).
  final VoidCallback? onRetry;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  void _retry() {
    widget.onRetry?.call();
    setState(() => _future = widget.load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        final Widget child;
        if (snap.hasError) {
          child = ErrorBox(onRetry: _retry, key: const ValueKey('error'));
        } else if (snap.connectionState != ConnectionState.done) {
          child = KeyedSubtree(
            key: const ValueKey('loading'),
            child: widget.loading(context),
          );
        } else {
          child = KeyedSubtree(
            key: const ValueKey('data'),
            child: widget.builder(context, snap.data as T),
          );
        }
        return AnimatedSwitcher(
          duration: AppMotion.entrance,
          switchInCurve: AppMotion.entranceCurve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          child: child,
        );
      },
    );
  }
}

class ErrorBox extends StatelessWidget {
  const ErrorBox({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: p.surfaceVariant,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: p.border),
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.cloud_off_outlined, color: p.textSecondary),
          Text("Couldn't load this section.", style: context.text.bodyMedium),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// Grey placeholder block that shimmers while loading.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: p.surfaceVariant,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (context.reduceMotion) return box;
    return Shimmer.fromColors(
      baseColor: p.surfaceVariant,
      highlightColor: p.surface,
      child: box,
    );
  }
}

import 'package:flutter/material.dart';

/// Gives [builder] a `hovered` flag from mouse enter / exit and keyboard
/// focus, so cards can lift on hover and when tabbed to.
class Hoverable extends StatefulWidget {
  const Hoverable({super.key, required this.builder, this.onTap, this.label});

  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;

  /// Screen-reader label for the tap action.
  final String? label;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(context, _hover || _focus);
    if (widget.onTap == null) {
      return MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: child,
      );
    }
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap!();
              return null;
            },
          ),
        },
        child: GestureDetector(onTap: widget.onTap, child: child),
      ),
    );
  }
}

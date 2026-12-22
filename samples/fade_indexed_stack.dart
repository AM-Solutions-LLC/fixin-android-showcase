// Excerpt from fixin for Android's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

import 'package:flutter/widgets.dart';

/// An [IndexedStack] that fades the newly selected child in over the old one.
///
/// Every child stays mounted, so a tab keeps its scroll position and state
/// across switches. Only the selected child takes taps and runs tickers. With
/// animations turned off in the system (`MediaQuery.disableAnimations`) the
/// switch is instant.
class FadeIndexedStack extends StatefulWidget {
  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 200),
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed && _previous != null) {
        setState(() => _previous = null);
      }
    });

  /// The child being faded out of, until the fade ends.
  int? _previous;

  @override
  void didUpdateWidget(FadeIndexedStack old) {
    super.didUpdateWidget(old);
    _fade.duration = widget.duration;
    if (old.index == widget.index) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _previous = null;
      _fade.value = 1;
      return;
    }
    _previous = old.index;
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  Widget _child(int i) {
    final selected = i == widget.index;
    final visible = selected || i == _previous;
    return KeyedSubtree(
      // Keyed so the incoming child can move to the top of the stack without
      // losing its state.
      key: ValueKey<int>(i),
      child: Offstage(
        offstage: !visible,
        child: TickerMode(
          enabled: visible,
          child: IgnorePointer(
            ignoring: !selected,
            child: FadeTransition(
              opacity: selected && _previous != null
                  ? _fade
                  : kAlwaysCompleteAnimation,
              child: widget.children[i],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = [
      for (var i = 0; i < widget.children.length; i++)
        if (i != widget.index) i,
      // Painted last, over the one it replaces.
      if (widget.index >= 0 && widget.index < widget.children.length)
        widget.index,
    ];
    return Stack(children: [for (final i in order) _child(i)]);
  }
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A spring that overshoots and swings back. Don't use it for opacity or sizes near zero, because
/// it goes past the end.
class Spring extends Curve {
  /// Lower [damping] swings more: 0.4 passes the end by a quarter, 0.6 by a tenth, 0.8 barely.
  const Spring(this.damping);

  final double damping;

  /// How far the swing has died down at the end of the animation.
  static const _decay = 6.5;

  @override
  double transformInternal(double t) {
    final speed = _decay / damping * sqrt(1 - damping * damping);
    return 1 - exp(-_decay * t) * (cos(speed * t) + _decay / speed * sin(speed * t));
  }
}

/// For small things under the finger.
const lively = Spring(0.42);

/// For cards and controls.
const bouncy = Spring(0.58);

/// For whole pages and sheets.
const gentle = Spring(0.72);

/// Fills one of [count] equal places with [child], and stretches like a drop on its way to another.
class SlidingHighlight extends StatefulWidget {
  const SlidingHighlight({
    super.key,
    required this.count,
    required this.selected,
    required this.child,
  });

  final int count;
  final int selected;
  final Widget child;

  @override
  State<SlidingHighlight> createState() => _SlidingHighlightState();
}

class _SlidingHighlightState extends State<SlidingHighlight> with SingleTickerProviderStateMixin {
  static const _ahead = Interval(0, 0.7, curve: gentle);
  static const _behind = Interval(0.1, 1, curve: bouncy);

  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
    value: 1,
  );

  /// The edges, counted in places.
  late double _fromLeft = widget.selected.toDouble();
  late double _fromRight = widget.selected + 1;

  /// The edge in front arrives first.
  (double, double) _edges(int target) {
    final goesRight = target > _fromLeft;
    double at(double from, double to, Curve curve) =>
        from + (to - from) * curve.transform(_move.value);
    final left = at(_fromLeft, target.toDouble(), goesRight ? _behind : _ahead);
    final right = at(_fromRight, target + 1, goesRight ? _ahead : _behind);
    // Squashes against the ends instead of leaving.
    return (left.clamp(0, widget.count - 0.5), right.clamp(0.5, widget.count.toDouble()));
  }

  @override
  void didUpdateWidget(SlidingHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    final (left, right) = _edges(oldWidget.selected);
    _fromLeft = left;
    _fromRight = right;
    _move.forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final place = constraints.maxWidth / widget.count;
      return AnimatedBuilder(
        animation: _move,
        builder: (_, child) {
          final (left, right) = _edges(widget.selected);
          return Stack(
            children: [
              Positioned(
                left: left * place,
                width: max(0, right - left) * place,
                top: 0,
                bottom: 0,
                child: child!,
              ),
            ],
          );
        },
        child: widget.child,
      );
    },
  );
}

/// Lists that stretch past their ends and spring back.
class BouncingScroll extends MaterialScrollBehavior {
  const BouncingScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}

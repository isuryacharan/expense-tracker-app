import 'dart:math';

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_theme.dart';
import 'bubble_painting.dart';

/// One bubble. Its size comes from [weight].
class BubbleData {
  const BubbleData({
    required this.id,
    required this.name,
    required this.amount,
    required this.label,
    required this.icon,
    required this.color,
    required this.weight,
    this.isClear = false,
  });

  final Object? id;
  final String name;
  final String amount;

  /// For screen readers.
  final String label;
  final IconData icon;
  final Color color;
  final int weight;
  final bool isClear;
}

/// Bubbles that float together, bump into each other, and can be thrown. The movement stops once
/// they have settled, so a still screen costs nothing.
class BubbleField extends StatefulWidget {
  const BubbleField({super.key, required this.bubbles, required this.onOpen});

  final List<BubbleData> bubbles;

  /// Called with the bubble's place on the screen.
  final void Function(BubbleData bubble, Offset center, double radius) onOpen;

  @override
  State<BubbleField> createState() => _BubbleFieldState();
}

class _Body {
  _Body(this.data, this.position) : paint = BubblePaint(data.color, isClear: data.isClear);

  BubbleData data;
  final BubblePaint paint;
  Offset position;
  Offset velocity = Offset.zero;
  double radius = 0;
  double growth = 0;
  double target = 0;

  /// Seconds until it starts to grow, so that new ones pop up one after another.
  double wait = 0;

  /// The size that the label was laid out for.
  double labelRadius = 1;
  Offset stretch = Offset.zero;
  Offset stretchSpeed = Offset.zero;

  /// How much light each neighbour gives. Follows the distance with a delay, because bumps make
  /// the distance jump.
  final glow = <_Body, double>{};
}

class _Frames extends ChangeNotifier {
  void next() => notifyListeners();
}

class _BubbleFieldState extends State<BubbleField> with SingleTickerProviderStateMixin {
  final _bodies = <_Body>[];
  final _frames = _Frames();
  late final Ticker _ticker = createTicker(_tick);
  final _random = Random(4);
  Duration _lastTick = Duration.zero;
  Size _size = Size.zero;

  /// Seconds since something last moved them. They slow down more and more.
  double _calm = 0;
  int _stillFrames = 0;

  _Body? _held;

  /// The bubble whose page is open. It bounces when the page has shrunk back into it.
  _Body? _opened;
  Animation<double>? _cover;
  Offset _finger = Offset.zero;
  Offset _grip = Offset.zero;

  @override
  void initState() {
    super.initState();
    bubbleProgram.addListener(_frames.next);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cover = ModalRoute.of(context)?.secondaryAnimation;
    if (cover == _cover) return;
    _cover?.removeStatusListener(_onCover);
    _cover = cover?..addStatusListener(_onCover);
  }

  void _onCover(AnimationStatus status) {
    final body = _opened;
    if (status != AnimationStatus.dismissed || body == null) return;
    _opened = null;
    if (!_bodies.contains(body)) return;
    body.growth += 260;
    _wake();
  }

  @override
  void didUpdateWidget(BubbleField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_size != Size.zero) _update();
  }

  @override
  void dispose() {
    _cover?.removeStatusListener(_onCover);
    bubbleProgram.removeListener(_frames.next);
    _ticker.dispose();
    for (final body in _bodies) {
      body.paint.dispose();
    }
    _frames.dispose();
    super.dispose();
  }

  /// Matches the bodies to the widget's bubbles. Those that left shrink away.
  void _update() {
    final radii = bubbleRadii(
      [for (final bubble in widget.bubbles) bubble.weight],
      area: _size.width * _size.height * 0.56,
      smallest: 25,
      largest: min(_size.width * 0.28, _size.height * 0.34),
    );
    final old = {for (final body in _bodies) body.data.id: body};
    var changed = false;
    final ids = <Object?>{};
    for (final (index, bubble) in widget.bubbles.indexed) {
      ids.add(bubble.id);
      var body = old[bubble.id];
      if (body == null) {
        final angle = index * 2.4;
        final distance = 14 + 26 * sqrt(index);
        body = _Body(bubble, _size.center(Offset(cos(angle), sin(angle)) * distance));
        body.wait = index * 0.05;
        _bodies.add(body);
      }
      body.data = bubble;
      body.paint
        ..color = bubble.color
        ..isClear = bubble.isClear;
      if ((body.target - radii[index]).abs() > 0.5) {
        changed = true;
        body
          ..target = radii[index]
          ..labelRadius = radii[index]
          ..velocity += Offset(_random.nextDouble() - 0.5, _random.nextDouble() - 0.7) * 70;
      }
    }
    for (final body in _bodies) {
      if (ids.contains(body.data.id) || body.target == 0) continue;
      changed = true;
      body.target = 0;
    }
    if (changed) _wake();
  }

  void _wake() {
    _calm = 0;
    _stillFrames = 0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      for (var i = 0; i < 400; i++) {
        _step(1 / 60);
      }
      _shine(double.infinity);
      _removeGone();
      _frames.next();
      return;
    }
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    // A long frame must not turn into a jump.
    final seconds = min((elapsed - _lastTick).inMicroseconds / 1e6, 1 / 30);
    _lastTick = elapsed;
    if (seconds <= 0) return;
    final before = [for (final body in _bodies) (body.position, body.radius)];
    _step(seconds / 2);
    _step(seconds / 2);
    // A tenth of the light counts like a pixel, so they don't stop halfway through a fade.
    var moved = _shine(seconds) * 10;
    for (final (index, (position, radius)) in before.indexed) {
      moved = max(moved, (_bodies[index].position - position).distance);
      moved = max(moved, (_bodies[index].radius - radius).abs());
    }
    _stillFrames = moved < 0.06 && _held == null && _bodies.every((body) => body.wait <= 0)
        ? _stillFrames + 1
        : 0;
    if (_removeGone()) setState(() {});
    _frames.next();
    if (_stillFrames > 12 || (_calm > 9 && _held == null)) _ticker.stop();
  }

  bool _removeGone() {
    final count = _bodies.length;
    _bodies.removeWhere((body) {
      if (body.target > 0 || body.radius > 1) return false;
      for (final other in _bodies) {
        other.glow.remove(body);
      }
      body.paint.dispose();
      return true;
    });
    return _bodies.length != count;
  }

  /// Moves each glow towards what the distances ask for. Returns the largest change.
  double _shine(double dt) {
    final part = 1 - exp(-dt / 0.16);
    var largest = 0.0;
    for (final body in _bodies) {
      for (final other in _bodies) {
        if (other == body || other.data.isClear) continue;
        final gap = (other.position - body.position).distance - body.radius - other.radius;
        final closeness = (1 - max(0.0, gap - 6) / 54).clamp(0.0, 1.0);
        final target = closeness * closeness * (other.radius / 20).clamp(0.0, 1.0);
        final glow = body.glow[other] ?? 0;
        final change = (target - glow) * part;
        if (target == 0 && glow < 0.002) {
          body.glow.remove(other);
          continue;
        }
        body.glow[other] = glow + change;
        largest = max(largest, change.abs());
      }
    }
    return largest;
  }

  void _step(double dt) {
    if (_held == null) _calm += dt;
    final drag = 1.2 + _calm * _calm * 0.8;
    final middle = _size.center(Offset.zero);
    for (final body in _bodies) {
      if (body.wait > 0) {
        body.wait -= dt;
        continue;
      }
      body.growth += ((body.target - body.radius) * 170 - body.growth * 11) * dt;
      body.radius = max(0, body.radius + body.growth * dt);
      if (body == _held) {
        body.velocity = (_finger - body.position) * 16;
      } else {
        final pull = middle - body.position;
        body.velocity += Offset(pull.dx * 3.2, pull.dy * 4.6) * dt;
        body.velocity *= max(0, 1 - drag * dt);
      }
      body.position += body.velocity * dt;
      body.stretchSpeed += (body.stretch * -250 - body.stretchSpeed * 9) * dt;
      body.stretch += body.stretchSpeed * dt;
      // Many bumps in a row add up.
      final stretch = body.stretch.distance;
      if (stretch > largestStretch) {
        body
          ..stretch *= largestStretch / stretch
          ..stretchSpeed = Offset.zero;
      }
    }
    for (var round = 0; round < 4; round++) {
      for (var i = 0; i < _bodies.length; i++) {
        for (var j = i + 1; j < _bodies.length; j++) {
          _separate(_bodies[i], _bodies[j], isFirst: round == 0);
        }
      }
      for (final body in _bodies) {
        if (body != _held) _keepInside(body);
      }
    }
  }

  void _separate(_Body a, _Body b, {required bool isFirst}) {
    if (a.radius < 3 || b.radius < 3) return;
    final between = b.position - a.position;
    final distance = max(between.distance, 0.01);
    final overlap = a.radius + b.radius + 6 - distance;
    if (overlap <= 0) return;
    final direction = distance < 0.02 ? const Offset(1, 0) : between / distance;
    final massA = a.radius * a.radius;
    final massB = b.radius * b.radius;
    // The one under the finger doesn't give way.
    final partA = a == _held ? 0.0 : (b == _held ? 1.0 : massB / (massA + massB));
    final partB = 1 - partA;
    a.position -= direction * (overlap * partA * 0.8);
    b.position += direction * (overlap * partB * 0.8);
    if (!isFirst) return;
    final relative = b.velocity - a.velocity;
    final speed = relative.dx * direction.dx + relative.dy * direction.dy;
    if (speed >= 0) return;
    final push = -speed * 1.7;
    a.velocity -= direction * (push * partA);
    b.velocity += direction * (push * partB);
    final bump = (-speed / 1300).clamp(0.0, 0.2) * 28;
    if (bump < 0.2) return;
    a.stretchSpeed += direction * bump;
    b.stretchSpeed -= direction * bump;
  }

  void _keepInside(_Body body) {
    final edge = body.radius + 4;
    var Offset(:dx, :dy) = body.position;
    var Offset(dx: vx, dy: vy) = body.velocity;
    if (dx < edge) {
      dx = edge;
      vx = vx.abs() * 0.75;
    } else if (dx > _size.width - edge) {
      dx = _size.width - edge;
      vx = -vx.abs() * 0.75;
    }
    if (dy < edge) {
      dy = edge;
      vy = vy.abs() * 0.7;
    } else if (dy > _size.height - edge) {
      dy = _size.height - edge;
      vy = -vy.abs() * 0.7;
    }
    body
      ..position = Offset(dx, dy)
      ..velocity = Offset(vx, vy);
  }

  _Body? _bodyAt(Offset point) => _bodies
      .where((body) => body.target > 0 && (body.position - point).distance < max(body.radius, 24))
      .firstOrNull;

  void _onTapDown(TapDownDetails details) {
    final body = _bodyAt(details.localPosition);
    if (body == null) return;
    body.growth -= 120;
    _wake();
  }

  void _onTapUp(TapUpDetails details) {
    final body = _bodyAt(details.localPosition);
    if (body != null) return _open(body);
    // A tap between bubbles pushes them away.
    HapticFeedback.lightImpact();
    for (final body in _bodies) {
      final away = body.position - details.localPosition;
      final push = max(0.0, 1 - away.distance / 260) * 520;
      if (push == 0) continue;
      final direction = away / max(away.distance, 0.01);
      body
        ..velocity += direction * push
        ..stretchSpeed += direction * (push / 110);
    }
    _wake();
  }

  void _open(_Body body) {
    HapticFeedback.selectionClick();
    _opened = body;
    final box = context.findRenderObject()! as RenderBox;
    widget.onOpen(body.data, box.localToGlobal(body.position), body.radius);
  }

  void _onPanStart(DragStartDetails details) {
    final body = _bodyAt(details.localPosition);
    if (body == null) return;
    HapticFeedback.selectionClick();
    _held = body;
    _finger = body.position;
    _grip = body.position - details.localPosition;
    _wake();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_held == null) return;
    _finger = details.localPosition + _grip;
    _wake();
  }

  void _letGo([Offset velocity = Offset.zero]) {
    final body = _held;
    if (body == null) return;
    _held = null;
    final speed = velocity.distance;
    body.velocity = speed > 1500 ? velocity * (1500 / speed) : velocity;
    _wake();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      if (size != _size && size.width > 0 && size.height > 60) {
        final isFirst = _size == Size.zero;
        _size = size;
        if (isFirst) {
          _update();
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(_update);
          });
        }
      }
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: (details) => _letGo(details.velocity.pixelsPerSecond),
        onPanCancel: _letGo,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _FieldPainter(_bodies, _frames, isDark: AppColors.of(context).isDark),
            child: Flow(
              clipBehavior: Clip.none,
              delegate: _LabelDelegate(_bodies, _frames),
              children: [
                for (final body in _bodies)
                  Semantics(
                    key: ValueKey(body.data.id),
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: body.data.label,
                    onTap: () => _open(body),
                    child: BubbleLabel(
                      radius: body.labelRadius,
                      icon: body.data.icon,
                      amount: body.data.amount,
                      name: body.data.name,
                      isClear: body.data.isClear,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _FieldPainter extends CustomPainter {
  _FieldPainter(this.bodies, Listenable frames, {required this.isDark}) : super(repaint: frames);

  final List<_Body> bodies;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    for (final body in bodies) {
      body.paint.paintShadow(canvas, body.position, body.radius, isDark: isDark);
    }
    for (final body in bodies) {
      body.paint.paint(
        canvas,
        body.position,
        body.radius,
        isDark: isDark,
        stretch: body.stretch,
        near: _near(body),
      );
    }
  }

  List<NearLight> _near(_Body body) {
    final lights = <NearLight>[];
    for (final MapEntry(key: other, value: strength) in body.glow.entries) {
      final between = other.position - body.position;
      final distance = between.distance;
      if (distance < 1) continue;
      lights.add((direction: between / distance, strength: strength, color: other.data.color));
    }
    return brightestLights(lights);
  }

  @override
  bool shouldRepaint(_FieldPainter old) => true;
}

class _LabelDelegate extends FlowDelegate {
  _LabelDelegate(this.bodies, Listenable frames) : super(repaint: frames);

  final List<_Body> bodies;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  void paintChildren(FlowPaintingContext context) {
    for (var i = 0; i < min(context.childCount, bodies.length); i++) {
      final body = bodies[i];
      final scale = body.radius / body.labelRadius;
      if (scale < 0.05) continue;
      // Labels are above all bubbles, so leave out those that a later bubble covers.
      final isCovered = bodies
          .skip(i + 1)
          .any((other) => (other.position - body.position).distance < other.radius);
      if (isCovered) continue;
      final size = context.getChildSize(i)!;
      context.paintChild(
        i,
        transform: Matrix4.identity()
          ..translateByDouble(
            body.position.dx - size.width / 2 * scale,
            body.position.dy - size.height / 2 * scale,
            0,
            1,
          )
          ..scaleByDouble(scale, scale, 1, 1),
        opacity: scale.clamp(0.0, 1.0),
      );
    }
  }

  @override
  bool shouldRepaint(_LabelDelegate old) => true;

  @override
  bool shouldRelayout(_LabelDelegate old) => true;
}

/// What a bubble says. Small ones only have room for the icon.
class BubbleLabel extends StatelessWidget {
  const BubbleLabel({
    super.key,
    required this.radius,
    required this.icon,
    required this.name,
    this.amount,
    this.isClear = false,
  });

  final double radius;
  final IconData icon;
  final String name;

  /// Without one, the name always shows.
  final String? amount;
  final bool isClear;

  @override
  Widget build(BuildContext context) {
    final color = isClear ? AppColors.of(context).ink : Colors.white;
    final amount = this.amount;
    return SizedBox.square(
      dimension: radius * 2,
      child: MediaQuery.withNoTextScaling(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: (radius * 0.36).clamp(18, 30)),
              if (amount != null && radius >= 34)
                Padding(
                  padding: EdgeInsets.only(top: radius >= 53 ? 5 : 2),
                  child: SizedBox(
                    width: radius * 1.66,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        amount,
                        style: AppText.amount.copyWith(
                          color: color,
                          fontSize: (radius * 0.265).clamp(12, 21),
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                  ),
                ),
              if (amount == null || radius >= 53)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: SizedBox(
                    width: radius * 1.6,
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(
                        color: color.withValues(alpha: 0.94),
                        fontSize: 12,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single bubble that stays in its place.
class GlassBubble extends StatefulWidget {
  const GlassBubble({
    super.key,
    required this.radius,
    required this.color,
    required this.icon,
    required this.name,
  });

  final double radius;
  final Color color;
  final IconData icon;
  final String name;

  @override
  State<GlassBubble> createState() => _GlassBubbleState();
}

class _GlassBubbleState extends State<GlassBubble> {
  late final _paint = BubblePaint(widget.color);

  @override
  void dispose() {
    _paint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(
      _paint..color = widget.color,
      widget.color,
      isDark: AppColors.of(context).isDark,
    ),
    child: BubbleLabel(radius: widget.radius, icon: widget.icon, name: widget.name),
  );
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.bubble, this.color, {required this.isDark}) : super(repaint: bubbleProgram);

  final BubblePaint bubble;
  final Color color;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    bubble
      ..paintShadow(canvas, center, size.width / 2, isDark: isDark)
      ..paint(canvas, center, size.width / 2, isDark: isDark);
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.bubble != bubble || old.color != color || old.isDark != isDark;
}

/// Grows a bubble until it is the page, and shrinks it back when the page closes.
class BubbleRoute<T> extends PageRouteBuilder<T> {
  BubbleRoute(Widget page, {required Offset center, required double radius})
    : super(
        pageBuilder: (_, _, _) => page,
        transitionDuration: const Duration(milliseconds: 620),
        reverseTransitionDuration: const Duration(milliseconds: 460),
        transitionsBuilder: (_, animation, _, child) {
          final growth = CurvedAnimation(
            parent: animation,
            curve: const Cubic(0.4, 0, 0.1, 1),
            reverseCurve: const Cubic(0.4, 0, 0.1, 1).flipped,
          );
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.16)),
            child: ClipPath(clipper: _CircleClipper(growth, center, radius), child: child),
          );
        },
      );
}

class _CircleClipper extends CustomClipper<Path> {
  _CircleClipper(this.growth, this.center, this.radius) : super(reclip: growth);

  final Animation<double> growth;
  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) {
    if (growth.value >= 1) return Path()..addRect(Offset.zero & size);
    final farthest = Offset(
      max(center.dx, size.width - center.dx),
      max(center.dy, size.height - center.dy),
    ).distance;
    return Path()..addOval(
      Rect.fromCircle(center: center, radius: radius + (farthest - radius) * growth.value),
    );
  }

  @override
  bool shouldReclip(_CircleClipper old) => old.growth != growth;
}

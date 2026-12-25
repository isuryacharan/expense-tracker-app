import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The compiled bubble shader. Null until it has loaded, and in tests: bubbles are plain then.
final bubbleProgram = ValueNotifier<ui.FragmentProgram?>(null);

Future<void> loadBubbleShader() async {
  try {
    bubbleProgram.value = await ui.FragmentProgram.fromAsset('shaders/bubble.frag');
  } on Object {
    // Plain bubbles still work.
  }
}

/// A coloured light on a bubble's edge, from the bubble in that [direction].
typedef NearLight = ({Offset direction, double strength, Color color});

/// How many neighbours the shader can take.
const _nearCount = 8;

/// The brightest lights that the shader has room for. The first one left out dims the others by its
/// own strength, so a light has always faded to nothing when another takes its place.
List<NearLight> brightestLights(List<NearLight> lights) {
  if (lights.length <= _nearCount) return lights;
  final sorted = [...lights]..sort((a, b) => b.strength.compareTo(a.strength));
  final cut = sorted[_nearCount].strength;
  return [
    for (final light in sorted.take(_nearCount))
      (direction: light.direction, strength: light.strength - cut, color: light.color),
  ];
}

/// More stretch than this would leave the area that a bubble is drawn in.
const largestStretch = 0.42;

/// What a bubble looks like, apart from where it is.
class BubblePaint {
  BubblePaint(this.color, {this.isClear = false});

  Color color;
  bool isClear;
  ui.FragmentShader? _shader;
  ui.FragmentProgram? _program;

  static final _shadowPaints = <bool, Paint>{};

  static Paint _shadowPaint(bool isDark) =>
      _shadowPaints[isDark] ??= Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [
            for (final part in const [1.0, 0.85, 0.35, 0.0])
              Color.fromRGBO(
                isDark ? 0 : 40,
                isDark ? 0 : 46,
                isDark ? 0 : 72,
                part * (isDark ? 0.42 : 0.2),
              ),
          ],
          const [0, 0.45, 0.75, 1],
        );

  void paintShadow(Canvas canvas, Offset center, double radius, {required bool isDark}) {
    if (radius < 1) return;
    canvas
      ..save()
      ..translate(center.dx, center.dy + radius * 0.52)
      ..scale(radius * 1.12, radius * 0.92)
      ..drawCircle(Offset.zero, 1, _shadowPaint(isDark))
      ..restore();
  }

  void paint(
    Canvas canvas,
    Offset center,
    double radius, {
    required bool isDark,
    Offset stretch = Offset.zero,
    List<NearLight> near = const [],
  }) {
    if (radius < 1) return;
    final program = bubbleProgram.value;
    if (program == null) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center - Offset(radius * 0.4, radius * 0.6),
            radius * 1.7,
            isClear
                ? [const Color(0x66FFFFFF), const Color(0x26FFFFFF)]
                : [Color.lerp(color, Colors.white, 0.1)!, Color.lerp(color, Colors.black, 0.45)!],
          ),
      );
      return;
    }
    if (_program != program) {
      _program = program;
      _shader?.dispose();
      _shader = program.fragmentShader();
    }
    final values = [
      center.dx, center.dy, radius, isDark ? 1.0 : 0.0, //
      color.r, color.g, color.b, isClear ? 1.0 : 0.0,
      stretch.dx, stretch.dy,
      for (var i = 0; i < _nearCount; i++)
        ...i < near.length
            ? [near[i].direction.dx, near[i].direction.dy, near[i].strength, 0.0]
            : const [0.0, 0.0, 0.0, 0.0],
      for (var i = 0; i < _nearCount; i++)
        ...i < near.length
            ? [near[i].color.r, near[i].color.g, near[i].color.b, 0.0]
            : const [0.0, 0.0, 0.0, 0.0],
    ];
    final shader = _shader!;
    for (final (index, value) in values.indexed) {
      shader.setFloat(index, value);
    }
    canvas.drawRect(
      Rect.fromCircle(center: center, radius: radius * 1.15 + 2),
      Paint()..shader = shader,
    );
  }

  void dispose() {
    _shader?.dispose();
    _shader = null;
    _program = null;
  }
}

/// Radii that together fill [area], so that a bubble's size shows its share. The smallest stay big
/// enough to tap, and the largest leaves room for others.
List<double> bubbleRadii(
  List<int> weights, {
  required double area,
  required double smallest,
  required double largest,
}) {
  if (weights.isEmpty) return const [];
  // A little flatter than the true share, so that small categories stay readable.
  final shares = [for (final weight in weights) pow(max(weight, 0), 0.86).toDouble()];
  List<double> radii(double scale) => [
    for (final share in shares) (scale * sqrt(share)).clamp(smallest, largest),
  ];
  var low = 0.0;
  // Only the largest reaches the limit, so that sizes stay comparable.
  var high = largest / sqrt(max(shares.reduce(max), 1));
  for (var i = 0; i < 40; i++) {
    final middle = (low + high) / 2;
    final used = radii(middle).fold(0.0, (sum, r) => sum + pi * r * r);
    used > area ? high = middle : low = middle;
  }
  return radii(low);
}

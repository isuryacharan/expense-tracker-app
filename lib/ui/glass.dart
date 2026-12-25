import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_icons.dart';
import 'app_theme.dart';
import 'springs.dart';

/// A frosted panel with a hairline that catches the light at two corners.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 26,
    this.padding = EdgeInsets.zero,
    this.blur = false,
    this.isBlurring = true,
    this.color,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  /// Blurs what moves behind it. Costly, so only for small things that float above a page.
  final bool blur;

  /// Pauses the blur, without rebuilding the child.
  final bool isBlurring;

  /// Replaces the see-through fill.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final panel = CustomPaint(
      painter: GlassPainter(AppColors.of(context), radius: radius, color: color),
      child: Padding(padding: padding, child: child),
    );
    if (!blur) return panel;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        enabled: isBlurring,
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: panel,
      ),
    );
  }
}

class GlassPainter extends CustomPainter {
  const GlassPainter(
    this.colors, {
    required this.radius,
    this.color,
    this.opensAbove = false,
    this.opensBelow = false,
  });

  final AppColors colors;
  final double radius;
  final Color? color;

  /// For one row of a long panel, which carries on above or below.
  final bool opensAbove;
  final bool opensBelow;

  @override
  void paint(Canvas canvas, Size size) {
    var rect = Offset.zero & size;
    final isPart = opensAbove || opensBelow;
    if (isPart) {
      canvas
        ..save()
        ..clipRect(rect);
      rect = Rect.fromLTRB(
        0,
        opensAbove ? -radius * 2 : 0,
        size.width,
        size.height + (opensBelow ? radius * 2 : 0),
      );
    }
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final fill = Paint();
    if (color != null || isPart) {
      fill.color = color ?? Color.lerp(colors.fill, colors.fillEnd, 0.5)!;
    } else {
      fill.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colors.fill, colors.fillEnd],
      ).createShader(rect);
    }
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (isPart) {
      outline.color = colors.edge;
    } else {
      outline.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colors.highlight,
          colors.edge,
          colors.edge,
          colors.highlight.withValues(alpha: 0.2),
        ],
        stops: const [0, 0.4, 0.7, 1],
      ).createShader(rect);
    }
    canvas.drawRRect(shape, fill);
    // A hairline on a solid colour only looks rough.
    if ((color?.a ?? 0) < 1) canvas.drawRRect(shape.deflate(0.5), outline);
    if (isPart) canvas.restore();
  }

  @override
  bool shouldRepaint(GlassPainter old) =>
      old.colors != colors ||
      old.radius != radius ||
      old.color != color ||
      old.opensAbove != opensAbove ||
      old.opensBelow != opensBelow;
}

/// Shrinks a little under the finger, with a light tick.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.selected,
    this.scale = 0.93,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Told to screen readers. Null when it can't be selected.
  final bool? selected;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _isDown = false;

  void _setDown(bool isDown) {
    if (mounted && _isDown != isDown) setState(() => _isDown = isDown);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final onLongPress = widget.onLongPress;
    if (onTap == null && onLongPress == null) return widget.child;
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setDown(true),
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap();
              },
        onLongPress: onLongPress == null
            ? null
            : () {
                _setDown(false);
                HapticFeedback.mediumImpact();
                onLongPress();
              },
        child: AnimatedScale(
          scale: _isDown ? widget.scale : 1,
          duration: Duration(milliseconds: _isDown ? 110 : 700),
          curve: _isDown ? Curves.easeOut : lively,
          child: widget.child,
        ),
      ),
    );
  }
}

/// A round glass button with only an icon.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isFlat = false,
    this.isFilled = false,
  });

  final IconData icon;

  /// Also its name for screen readers.
  final String tooltip;
  final VoidCallback? onPressed;

  /// Without its own glass, for use on a panel.
  final bool isFlat;

  /// In the ink colour, for the main action.
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final button = SizedBox.square(
      dimension: 48,
      child: Icon(icon, size: 20, color: isFilled ? colors.base : colors.ink),
    );
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        scale: 0.84,
        child: AnimatedOpacity(
          opacity: onPressed == null ? 0.3 : 1,
          duration: const Duration(milliseconds: 250),
          child: isFlat
              ? button
              : Glass(
                  radius: 24,
                  blur: !isFilled,
                  color: isFilled ? colors.ink : null,
                  child: button,
                ),
        ),
      ),
    );
  }
}

/// A button with words. The filled one is for the main action.
class PillButton extends StatelessWidget {
  const PillButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.isFilled = false,
    this.isDanger = false,
    this.isWide = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isFilled;
  final bool isDanger;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = isFilled ? colors.base : (isDanger ? colors.danger : colors.ink);
    return Pressable(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: onPressed == null ? 0.38 : 1,
        duration: const Duration(milliseconds: 250),
        child: Glass(
          radius: 26,
          color: isFilled ? (isDanger ? colors.danger : colors.ink) : null,
          padding: EdgeInsets.symmetric(horizontal: isWide ? 22 : 18),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: isWide ? 54 : 48),
            child: Row(
              mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                if (icon != null) Icon(icon, size: 18, color: color),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.row.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One of a row of filters.
class GlassChip extends StatelessWidget {
  const GlassChip(this.label, {super.key, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: Glass(
        radius: 24,
        color: selected ? colors.ink : null,
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
        child: Text(
          label,
          style: AppText.row.copyWith(
            fontSize: 13.5,
            height: 1.45,
            color: selected ? colors.base : colors.ink,
          ),
        ),
      ),
    );
  }
}

/// An icon in a soft disc of its colour.
class IconOrb extends StatelessWidget {
  const IconOrb(this.icon, {super.key, this.color = const Color(0xFF8D929E)});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
    child: Icon(icon, size: 19, color: Color.lerp(color, AppColors.of(context).ink, 0.22)),
  );
}

/// A line with an icon, a title, small print and something at the end.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.selected,
    this.maxTitleLines = 1,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? selected;
  final int maxTitleLines;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: selected,
    scale: 0.965,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          spacing: 12,
          children: [
            ?leading,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppText.row,
                    maxLines: maxTitleLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.small.copyWith(color: AppColors.of(context).soft),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}

/// Rows on one sheet of glass, with hairlines between them.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Container(height: 1, color: AppColors.of(context).line),
            child,
          ],
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(4, 24, 4, 8),
  });

  final String text;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(header: true, child: Text(text, style: AppText.heading)),
  );
}

/// The small arrow at the end of a row that opens something.
class RowArrow extends StatelessWidget {
  const RowArrow({super.key});

  @override
  Widget build(BuildContext context) =>
      Icon(AppIcons.caretRightBold, size: 16, color: AppColors.of(context).soft);
}

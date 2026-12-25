import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'springs.dart';

/// A large amount whose digits roll to their new values. The currency sign stands back.
class RollingAmount extends StatelessWidget {
  const RollingAmount(this.text, {super.key, this.style = AppText.bigAmount, this.semanticsLabel});

  /// For example "₹50,044" or "−₹20.50".
  final String text;
  final TextStyle style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final characters = text.split('');
    return Semantics(
      label: semanticsLabel ?? text,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, character) in characters.indexed)
              // Counted from the right, so that units stay units when the length changes.
              if (int.tryParse(character) case final digit?)
                TweenAnimationBuilder<double>(
                  key: ValueKey(characters.length - index),
                  tween: Tween(end: digit.toDouble()),
                  duration: still ? Duration.zero : Duration(milliseconds: 850 + index * 60),
                  curve: bouncy,
                  builder: (_, value, _) => _Digit(value, style),
                )
              else
                Text(
                  character,
                  textScaler: TextScaler.noScaling,
                  style: character == '₹'
                      ? style.copyWith(
                          color: style.color?.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w500,
                        )
                      : style,
                ),
          ],
        ),
      ),
    );
  }
}

class _Digit extends StatelessWidget {
  const _Digit(this.value, this.style);

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    // The spring can pass 9 or 0, so the digits go round.
    final lower = value.floor();
    final part = value - lower;
    Widget digit(int number) =>
        Text('${number % 10}', style: style, textScaler: TextScaler.noScaling);
    if (part < 0.001) return digit(lower);
    return ClipRect(
      child: Stack(
        children: [
          FractionalTranslation(
            translation: Offset(0, -part),
            child: Opacity(opacity: 1 - part, child: digit(lower)),
          ),
          FractionalTranslation(
            translation: Offset(0, 1 - part),
            child: Opacity(opacity: part, child: digit(lower + 1)),
          ),
        ],
      ),
    );
  }
}

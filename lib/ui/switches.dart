import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_theme.dart';
import 'glass.dart';

/// Two or three choices with a highlight that slides between them.
class SlidingChoice extends StatelessWidget {
  const SlidingChoice({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final void Function(int index) onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Glass(
      radius: 26,
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 46,
        child: Stack(
          children: [
            AnimatedAlign(
              alignment: Alignment(-1 + 2 * selected / (labels.length - 1), 0),
              duration: const Duration(milliseconds: 420),
              curve: appCurve,
              child: FractionallySizedBox(
                widthFactor: 1 / labels.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.ink,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final (index, label) in labels.indexed)
                  Expanded(
                    child: Pressable(
                      onTap: () => onSelected(index),
                      selected: index == selected,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 260),
                          style: AppText.row.copyWith(
                            fontFamily: 'InterTight',
                            color: index == selected ? colors.base : colors.ink,
                          ),
                          child: Text(label),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// On or off. The row around it takes the tap.
class GlassSwitch extends StatelessWidget {
  const GlassSwitch({super.key, required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      toggled: isOn,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.ink.withValues(alpha: isOn ? 1 : 0.18),
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 380),
          curve: appCurve,
          alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isOn ? colors.base : Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

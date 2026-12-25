import 'package:material_ui/material_ui.dart';

import '../ui/app_colors.dart';
import '../ui/app_theme.dart';

/// A centred message for empty and error states.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.title, required this.text, this.actions = const []});

  final String title;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(title, style: AppText.heading, textAlign: TextAlign.center),
          Text(
            text,
            style: AppText.body.copyWith(color: AppColors.of(context).soft),
            textAlign: TextAlign.center,
          ),
          if (actions.isNotEmpty) const SizedBox(height: 6),
          ...actions,
        ],
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';

/// A centred message for empty and error states.
class Notice extends StatelessWidget {
  const Notice({super.key, required this.title, required this.text, this.actions = const []});

  final String title;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(title, style: textTheme.titleMedium, textAlign: TextAlign.center),
            Text(text, style: textTheme.bodyMedium, textAlign: TextAlign.center),
            ...actions,
          ],
        ),
      ),
    );
  }
}

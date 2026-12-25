import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_theme.dart';
import 'glass.dart';
import 'springs.dart';

/// Asks something from the bottom of the screen. Returns null when it is closed.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  String? text,
  required List<Widget> Function(BuildContext context) children,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: const Color(0x80000000),
  sheetAnimationStyle: const AnimationStyle(
    duration: Duration(milliseconds: 640),
    reverseDuration: Duration(milliseconds: 260),
    curve: gentle,
  ),
  builder: (context) => AppSheet(title: title, text: text, children: children(context)),
);

/// Yes or no, for something that can't be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async =>
    await showAppSheet<bool>(
      context,
      title: title,
      text: text,
      children: (context) => [
        const SizedBox(height: 16),
        PillButton(
          action,
          isWide: true,
          isFilled: true,
          isDanger: true,
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 8),
        PillButton('Cancel', isWide: true, onPressed: () => Navigator.pop(context, false)),
      ],
    ) ??
    false;

class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.title, this.text, required this.children});

  final String title;
  final String? text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        8 + MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Glass(
        radius: 34,
        color: colors.surface,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: DefaultTextStyle.merge(
              style: AppText.body.copyWith(color: colors.ink),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Grabber(),
                  const SizedBox(height: 14),
                  Semantics(header: true, child: Text(title, style: AppText.heading)),
                  if (text != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 6),
                      child: Text(text!, style: AppText.body.copyWith(color: colors.soft)),
                    ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Grabber extends StatelessWidget {
  const Grabber({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.of(context).ink.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

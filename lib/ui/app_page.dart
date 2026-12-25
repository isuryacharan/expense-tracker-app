import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_icons.dart';
import 'app_theme.dart';
import 'glass.dart';
import 'springs.dart';

/// How far below the status bar a page's content starts, next to or under its buttons.
const pageTop = 10.0;
const pageTopUnderBar = 70.0;

/// Room for the floating tabs.
const tabsHeight = 62.0;
const tabsMargin = 12.0;

/// A page on its soft lights. The content scrolls under the floating [bar].
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.body,
    this.ground = Ground.activity,
    this.background,
    this.hasDarkTop = false,
    this.bar,
  });

  final Widget body;
  final Ground ground;

  /// Replaces the ground.
  final Widget? background;

  /// Whether the status icons must be white in light mode too.
  final bool hasDarkTop;
  final Widget? bar;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final style = colors.isDark || hasDarkTop
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion(
      value: style.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: DefaultTextStyle.merge(
          style: AppText.body.copyWith(color: colors.ink),
          child: Stack(
            children: [
              Positioned.fill(child: background ?? GroundView(ground)),
              Positioned.fill(child: body),
              if (bar != null) Positioned(top: safeTop + pageTop, left: 16, right: 16, child: bar!),
            ],
          ),
        ),
      ),
    );
  }
}

class GroundView extends StatelessWidget {
  const GroundView(this.ground, {super.key});

  final Ground ground;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    Widget light(Color color, Alignment center, double radius) => AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: center,
          radius: radius,
          colors: [
            color,
            color.withValues(alpha: color.a * 0.55),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
    );
    return RepaintBoundary(
      child: ColoredBox(
        color: colors.base,
        child: Stack(
          fit: StackFit.expand,
          children: [
            light(ground.top(colors), const Alignment(-0.8, -0.95), 1.5),
            light(ground.side(colors), const Alignment(1.1, 0), 1.6),
          ],
        ),
      ),
    );
  }
}

/// Back on the left, [actions] on the right.
class PageBar extends StatelessWidget {
  const PageBar({super.key, this.showBack = true, this.actions = const []});

  final bool showBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      if (showBack)
        RoundButton(
          icon: AppIcons.caretLeftBold,
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
      const Spacer(),
      ...actions,
    ],
  );
}

/// Replaces a page's bar while the owner selects things to merge.
class SelectionBar extends StatelessWidget {
  const SelectionBar({super.key, required this.title, required this.onStop, required this.onMerge});

  final String title;
  final VoidCallback onStop;
  final VoidCallback? onMerge;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      RoundButton(icon: AppIcons.xBold, tooltip: 'Stop selecting', onPressed: onStop),
      Expanded(
        child: Glass(
          radius: 24,
          blur: true,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Text(title, style: AppText.row, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
      PillButton('Merge', onPressed: onMerge, isFilled: true),
    ],
  );
}

/// The large title at the top of a page, which scrolls away with the content.
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
    child: Semantics(header: true, child: Text(text, style: AppText.title)),
  );
}

/// Pages rise and fade in over the one before.
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute(Widget page)
    : super(
        pageBuilder: (_, _, _) => page,
        transitionDuration: const Duration(milliseconds: 620),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        transitionsBuilder: (_, animation, _, child) {
          final motion = CurvedAnimation(
            parent: animation,
            curve: gentle,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0, 0.35),
              reverseCurve: Curves.easeIn,
            ),
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.09), end: Offset.zero).animate(motion),
              child: child,
            ),
          );
        },
      );
}

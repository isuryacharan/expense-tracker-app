import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Text styles. Numbers use figures of equal width, so amounts line up.
abstract final class AppText {
  static const _figures = [FontFeature.tabularFigures()];

  static const title = TextStyle(
    fontSize: 34,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.3,
  );
  static const heading = TextStyle(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static const row = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );
  static const small = TextStyle(fontSize: 13.5, height: 1.35, fontWeight: FontWeight.w500);
  static const body = TextStyle(fontSize: 15.5, height: 1.4, fontWeight: FontWeight.w500);
  static const amount = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    fontFeatures: _figures,
  );
  static const bigAmount = TextStyle(
    fontSize: 56,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -2.8,
    fontFeatures: _figures,
  );
}

const appCurve = Cubic(0.22, 1, 0.36, 1);

/// Material supplies the plumbing, such as text fields and selection handles, but no visible style.
ThemeData appTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: color, width: 1.5),
  );
  return ThemeData(
    brightness: brightness,
    fontFamily: 'InterTight',
    scaffoldBackgroundColor: colors.base,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(seedColor: colors.ink, brightness: brightness).copyWith(
      primary: colors.ink,
      onPrimary: colors.base,
      surface: colors.surface,
      onSurface: colors.ink,
      error: colors.danger,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.ink,
      selectionColor: colors.ink.withValues(alpha: 0.2),
      selectionHandleColor: colors.ink,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      labelStyle: AppText.body.copyWith(color: colors.soft),
      helperStyle: AppText.small.copyWith(color: colors.soft),
      errorStyle: AppText.small.copyWith(color: colors.danger),
      enabledBorder: border(colors.line),
      focusedBorder: border(colors.ink),
      errorBorder: border(colors.danger),
      focusedErrorBorder: border(colors.danger),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(12)),
      textStyle: AppText.small.copyWith(color: colors.base),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
  );
}

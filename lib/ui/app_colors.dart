import 'package:material_ui/material_ui.dart';

import '../parsing/categorise.dart';
import 'app_icons.dart';

/// The colours for light and dark. Categories and accounts bring their own.
class AppColors {
  const AppColors._({
    required this.isDark,
    required this.ink,
    required this.soft,
    required this.line,
    required this.fill,
    required this.fillEnd,
    required this.highlight,
    required this.edge,
    required this.surface,
    required this.danger,
    required this.base,
  });

  final bool isDark;

  /// Text and icons.
  final Color ink;
  final Color soft;
  final Color line;

  /// Glass runs from [fill] to [fillEnd]. Its outline runs from [highlight] to [edge].
  final Color fill;
  final Color fillEnd;
  final Color highlight;
  final Color edge;

  /// Behind sheets, which must hide what they cover.
  final Color surface;
  final Color danger;

  /// Behind everything.
  final Color base;

  static const light = AppColors._(
    isDark: false,
    ink: Color(0xFF14151A),
    soft: Color(0xB814151A),
    line: Color(0x1714151A),
    fill: Color(0x99FFFFFF),
    fillEnd: Color(0x66FFFFFF),
    highlight: Color(0xFFFFFFFF),
    edge: Color(0x59FFFFFF),
    surface: Color(0xFFF7F7FA),
    danger: Color(0xFFB3261E),
    base: Color(0xFFECEEF3),
  );

  static const dark = AppColors._(
    isDark: true,
    ink: Color(0xFFF5F5F7),
    soft: Color(0xABF5F5F7),
    line: Color(0x17FFFFFF),
    fill: Color(0x17FFFFFF),
    fillEnd: Color(0x0DFFFFFF),
    highlight: Color(0x57FFFFFF),
    edge: Color(0x12FFFFFF),
    surface: Color(0xFF17181E),
    danger: Color(0xFFFF8A80),
    base: Color(0xFF090A0E),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// The two soft lights behind a page.
enum Ground {
  overview(Color(0xFFFFE3D6), Color(0xFFD6E2FF), Color(0xFF2B1720), Color(0xFF0F2140)),
  activity(Color(0xFFFFE9DD), Color(0xFFE2E9FB), Color(0xFF241A1C), Color(0xFF121B2E)),
  accounts(Color(0xFFD9ECEC), Color(0xFFDFE5FB), Color(0xFF0D2629), Color(0xFF141C36)),
  sorting(Color(0xFFFFE0E6), Color(0xFFDFE6FF), Color(0xFF2A1524), Color(0xFF13203C));

  const Ground(this._top, this._side, this._darkTop, this._darkSide);

  final Color _top;
  final Color _side;
  final Color _darkTop;
  final Color _darkSide;

  Color top(AppColors colors) => colors.isDark ? _darkTop : _top;
  Color side(AppColors colors) => colors.isDark ? _darkSide : _side;
}

/// Each group has its own family of hues, so a colour says what kind of spending it is.
extension CategoryLook on Category? {
  Color get color => switch (this) {
    Category.food => const Color(0xFFEA5A2C),
    Category.groceries => const Color(0xFFE24A3B),
    Category.shopping => const Color(0xFFD9761F),
    Category.personalCare => const Color(0xFFC8553D),
    Category.fuel => const Color(0xFF0D7F80),
    Category.transport => const Color(0xFF2F8C9C),
    Category.travel => const Color(0xFF12A093),
    Category.home => const Color(0xFF4A6CF0),
    Category.homeServices => const Color(0xFF5674D8),
    Category.bills => const Color(0xFF6380F0),
    Category.mobile => const Color(0xFF3650C9),
    Category.health => const Color(0xFFE04A7C),
    Category.education => const Color(0xFFA8478F),
    Category.entertainment => const Color(0xFFB83A78),
    Category.subscriptions => const Color(0xFFC9488F),
    Category.family => const Color(0xFFD95A84),
    Category.gifts => const Color(0xFFC2406A),
    Category.insurance => const Color(0xFF95772C),
    Category.loans => const Color(0xFFA8812A),
    Category.investments => const Color(0xFF6F8038),
    Category.taxes => const Color(0xFF8F7440),
    Category.charges => const Color(0xFFA06A38),
    Category.other => const Color(0xFF6F7686),
    null => const Color(0xFF8D929E),
  };

  IconData get icon => switch (this) {
    Category.food => AppIcons.forkKnife,
    Category.groceries => AppIcons.basket,
    Category.shopping => AppIcons.handbag,
    Category.personalCare => AppIcons.barbell,
    Category.fuel => AppIcons.gasPump,
    Category.transport => AppIcons.car,
    Category.travel => AppIcons.airplaneTilt,
    Category.home => AppIcons.houseLine,
    Category.homeServices => AppIcons.wrench,
    Category.bills => AppIcons.lightning,
    Category.mobile => AppIcons.deviceMobile,
    Category.health => AppIcons.heartbeat,
    Category.education => AppIcons.graduationCap,
    Category.entertainment => AppIcons.filmSlate,
    Category.subscriptions => AppIcons.repeat,
    Category.family => AppIcons.usersThree,
    Category.gifts => AppIcons.gift,
    Category.insurance => AppIcons.shieldCheck,
    Category.loans => AppIcons.handCoins,
    Category.investments => AppIcons.plant,
    Category.taxes => AppIcons.stamp,
    Category.charges => AppIcons.receipt,
    Category.other => AppIcons.dotsThree,
    null => AppIcons.question,
  };

  String get name => this?.label ?? 'Not sorted';
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../categories/category_suggester.dart';
import '../data/app_database.dart';
import '../notifications/spending_notifications.dart';
import '../sms/sms_reader.dart';
import '../ui/app_colors.dart';
import '../ui/app_icons.dart';
import '../ui/app_page.dart';
import '../ui/app_theme.dart';
import '../ui/glass.dart';
import '../ui/springs.dart';
import 'accounts/accounts_screen.dart';
import 'notifications/notification_controller.dart';
import 'overview/overview_screen.dart';
import 'transactions/transaction_list_controller.dart';
import 'transactions/transaction_list_screen.dart';

/// The three tabs. All show the same transactions, so they share a controller.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.loadSuggester,
    required this.notifications,
  });

  final SmsReader reader;
  final AppDatabase database;
  final Future<CategorySuggester> Function() loadSuggester;
  final SpendingNotifications notifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _grounds = [Ground.overview, Ground.activity, Ground.accounts];

  late final TransactionListController _controller;
  late final NotificationController _notifications;
  late final AppLifecycleListener _lifecycle;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _controller = TransactionListController(widget.reader, widget.database, widget.loadSuggester);
    _notifications = NotificationController(widget.notifications, _controller);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(_controller.refresh());
        unawaited(_notifications.reload());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _notifications.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    ground: _grounds[_tab],
    body: Stack(
      children: [
        Positioned.fill(
          child: IndexedStack(
            index: _tab,
            sizing: StackFit.expand,
            children: [
              for (final (index, screen) in [
                OverviewScreen(
                  reader: widget.reader,
                  database: widget.database,
                  controller: _controller,
                  notifications: _notifications,
                ),
                TransactionListScreen(
                  reader: widget.reader,
                  database: widget.database,
                  controller: _controller,
                ),
                AccountsScreen(
                  reader: widget.reader,
                  database: widget.database,
                  controller: _controller,
                ),
              ].indexed)
                _TabEntrance(isShown: index == _tab, child: screen),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: MediaQuery.paddingOf(context).bottom + tabsMargin,
          child: Center(
            child: HomeTabs(selected: _tab, onSelected: (tab) => setState(() => _tab = tab)),
          ),
        ),
      ],
    ),
  );
}

/// Lifts a tab into place each time it is opened.
class _TabEntrance extends StatefulWidget {
  const _TabEntrance({required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance> with SingleTickerProviderStateMixin {
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
    value: 1,
  );
  late final _fade = CurvedAnimation(parent: _entrance, curve: const Interval(0, 0.4));
  late final _rise = CurvedAnimation(parent: _entrance, curve: gentle);

  @override
  void didUpdateWidget(_TabEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isShown && !oldWidget.isShown) _entrance.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    _rise.dispose();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fade,
    child: SlideTransition(
      position: _rise.drive(Tween(begin: const Offset(0, 0.05), end: Offset.zero)),
      child: widget.child,
    ),
  );
}

/// The floating tabs. The highlight slides to the selected one.
class HomeTabs extends StatelessWidget {
  const HomeTabs({super.key, required this.selected, required this.onSelected});

  final int selected;
  final void Function(int tab) onSelected;

  static const _tabs = [
    ('Overview', AppIcons.chartDonutOutline, AppIcons.chartDonut),
    ('Activity', AppIcons.receiptOutline, AppIcons.receipt),
    ('Accounts', AppIcons.walletOutline, AppIcons.wallet),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Glass(
      blur: true,
      radius: tabsHeight / 2,
      // Stays readable over a list.
      color: colors.surface.withValues(alpha: 0.74),
      padding: const EdgeInsets.all(5),
      child: SizedBox(
        width: 264,
        height: tabsHeight - 10,
        child: Stack(
          children: [
            Positioned.fill(
              child: SlidingHighlight(
                count: _tabs.length,
                selected: selected,
                child: CustomPaint(
                  painter: GlassPainter(
                    colors,
                    radius: 26,
                    color: colors.isDark ? const Color(0x24FFFFFF) : const Color(0x14000000),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final (index, (label, icon, selectedIcon)) in _tabs.indexed)
                  Expanded(
                    child: Pressable(
                      onTap: () => onSelected(index),
                      selected: index == selected,
                      scale: 0.92,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              index == selected ? selectedIcon : icon,
                              size: 22,
                              color: index == selected ? colors.ink : colors.soft,
                            ),
                            const SizedBox(width: double.infinity, height: 2),
                            Text(
                              label,
                              maxLines: 1,
                              style: AppText.small.copyWith(
                                fontSize: 11.5,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: index == selected ? colors.ink : colors.soft,
                              ),
                            ),
                          ],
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

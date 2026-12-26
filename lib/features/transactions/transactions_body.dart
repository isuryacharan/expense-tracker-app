import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../../ui/springs.dart';
import '../notice.dart';
import 'transaction_list_controller.dart';

/// Handles loading, errors and an empty list, then shows [builder]. It must return a scrolling
/// widget, so that pull to refresh works.
class TransactionsBody extends StatefulWidget {
  const TransactionsBody({
    super.key,
    required this.controller,
    required this.builder,
    this.canPull = true,
  });

  final TransactionListController controller;
  final Widget Function(BuildContext context, List<SavedTransaction> transactions) builder;

  /// Whether pulling down checks for messages. An empty list can always be pulled.
  final bool canPull;

  @override
  State<TransactionsBody> createState() => _TransactionsBodyState();
}

class _TransactionsBodyState extends State<TransactionsBody> {
  RefreshIndicatorStatus? _refresh;

  TransactionListController get controller => widget.controller;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: controller, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final transactions = controller.transactions ?? const [];
    if (transactions.isEmpty) {
      if (controller.importFailed) {
        return Notice(
          title: 'Couldn’t read your messages',
          text: 'Check that SMS access is still allowed, then try again.',
          actions: [PillButton('Try again', isFilled: true, onPressed: controller.refresh)],
        );
      }
      if (controller.isFirstImport || controller.transactions == null) return const _Loading();
    }
    final isPulled = _refresh != null && _refresh != RefreshIndicatorStatus.canceled;
    return Stack(
      children: [
        Positioned.fill(
          child: RefreshIndicator.noSpinner(
            onRefresh: controller.refresh,
            notificationPredicate: (notification) =>
                notification.depth == 0 && (widget.canPull || transactions.isEmpty),
            onStatusChange: (status) =>
                setState(() => _refresh = status == RefreshIndicatorStatus.done ? null : status),
            child: transactions.isEmpty
                ? const _EmptyList()
                : widget.builder(context, transactions),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 640),
          curve: bouncy,
          top: isPulled ? MediaQuery.paddingOf(context).top + 12 : -70,
          left: 0,
          right: 0,
          child: Center(
            child: Glass(
              blur: true,
              radius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Text(
                _refresh == RefreshIndicatorStatus.drag ? 'Pull to check' : 'Checking messages…',
                style: AppText.row,
              ),
            ),
          ),
        ),
        if (controller.importFailed)
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + tabsHeight + tabsMargin * 2,
            child: Glass(
              blur: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
              child: AppRow(
                leading: const Icon(AppIcons.warningCircle, size: 22),
                title: controller.isInboxHidden
                    ? 'Android isn’t sharing your messages'
                    : 'Couldn’t check for new messages',
                subtitle: controller.isInboxHidden
                    ? 'In app settings, allow SMS again'
                    : 'Error: ${controller.importError}',
                maxTitleLines: 2,
                trailing: controller.isInboxHidden
                    ? PillButton('Settings', onPressed: controller.openAppSettings)
                    : PillButton('Try again', onPressed: controller.refresh),
              ),
            ),
          ),
      ],
    );
  }
}

/// Three bubbles that breathe while the inbox is read.
class _Loading extends StatefulWidget {
  const _Loading();

  @override
  State<_Loading> createState() => _LoadingState();
}

class _LoadingState extends State<_Loading> with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            for (final (index, color) in const [
              Color(0xFFEA5A2C),
              Color(0xFF4A6CF0),
              Color(0xFF12A093),
            ].indexed)
              ScaleTransition(
                scale: _breath.drive(
                  TweenSequence([
                    for (var i = 0; i < 3; i++)
                      TweenSequenceItem(
                        tween: Tween(
                          begin: 0.7,
                          end: i == index ? 1.1 : 0.7,
                        ).chain(CurveTween(curve: const _UpAndDown())),
                        weight: 1,
                      ),
                  ]),
                ),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
        const Text('Reading your messages…', style: AppText.row),
      ],
    ),
  );
}

class _UpAndDown extends Curve {
  const _UpAndDown();

  @override
  double transform(double t) => 4 * t * (1 - t);
}

/// Fills the screen but still scrolls, so pull to refresh works.
class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) => const CustomScrollView(
    physics: AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Notice(
          title: 'No transactions yet',
          text:
              'Payments from your bank, card, wallet, UPI and FASTag messages will appear here. '
              'Pull down to check again.',
        ),
      ),
    ],
  );
}

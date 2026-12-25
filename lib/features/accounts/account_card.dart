import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../parsing/accounts.dart';
import '../../parsing/parsed_transaction.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_theme.dart';
import '../../ui/rolling_amount.dart';
import '../../ui/springs.dart';
import '../transactions/transaction_format.dart';
import '../transactions/transaction_rows.dart';

/// An account as a bank card. It tilts towards the finger, and flies to its page when opened.
class AccountCard extends StatefulWidget {
  const AccountCard(
    this.account, {
    super.key,
    this.isSelected,
    this.onTap,
    this.onLongPress,
    this.explanation,
  });

  final Account account;

  /// Null when not selecting.
  final bool? isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Replaces the short line about where the balance comes from.
  final String? explanation;

  @override
  State<AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<AccountCard> {
  /// Where the finger is, from -1 to 1 in both directions. Zero when there is none.
  Offset _tilt = Offset.zero;

  void _follow(PointerEvent event) {
    final size = context.size;
    if (size == null) return;
    setState(
      () => _tilt = Offset(
        (event.localPosition.dx / size.width * 2 - 1).clamp(-1, 1),
        (event.localPosition.dy / size.height * 2 - 1).clamp(-1, 1),
      ),
    );
  }

  void _letGo() => setState(() => _tilt = Offset.zero);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: widget.onTap != null,
    selected: widget.isSelected,
    child: Listener(
      onPointerDown: _follow,
      onPointerMove: _follow,
      onPointerUp: (_) => _letGo(),
      onPointerCancel: (_) => _letGo(),
      child: GestureDetector(
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: TweenAnimationBuilder(
          tween: Tween(end: _tilt),
          duration: Duration(milliseconds: _tilt == Offset.zero ? 900 : 160),
          curve: _tilt == Offset.zero ? lively : Curves.easeOut,
          builder: (context, tilt, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateX(-tilt.dy * 0.14)
              ..rotateY(tilt.dx * 0.14),
            child: _surface(tilt, child!),
          ),
          child: _content(),
        ),
      ),
    ),
  );

  Widget _surface(Offset tilt, Widget child) {
    final (top, bottom) = widget.account.look;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x2EFFFFFF)),
          gradient: RadialGradient(
            center: Alignment(-0.75 + tilt.dx * 0.7, -1.2 + tilt.dy * 0.5),
            radius: 1.1,
            colors: const [Color(0x40FFFFFF), Color(0x00FFFFFF)],
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _content() {
    final account = widget.account;
    final balance = account.balance;
    final owed = account.owedMinor;
    final limit = account.creditLimitMinor;
    final isCard = account.type == AccountType.creditCard;
    final soft = AppText.small.copyWith(fontSize: 13, color: const Color(0xDEFFFFFF));
    return DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                spacing: 9,
                children: [
                  Icon(account.type.icon, size: 21, color: Colors.white),
                  Expanded(
                    child: Text(
                      account.label,
                      style: AppText.row,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.isSelected case final isSelected?)
                    SelectionMark(isSelected: isSelected, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (balance == null)
              Text(isCard ? 'Limit not reported' : 'Balance not reported', style: AppText.heading)
            else
              RollingAmount(
                formatTotal(balance.minor),
                style: AppText.pageAmount.copyWith(fontSize: 30, letterSpacing: -1),
              ),
            const SizedBox(height: 2),
            Text(widget.explanation ?? _shortExplanation(balance, isCard: isCard), style: soft),
            if (owed != null) Text('About ${formatTotal(owed)} owed', style: soft),
            if (owed != null && limit != null && limit > 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _Meter((owed / limit).clamp(0, 1)),
              ),
            if (account.type == null && widget.onTap != null)
              Text('Choose type', style: soft.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  String _shortExplanation(AccountBalance? balance, {required bool isCard}) {
    if (balance == null) return 'None of the messages mention it.';
    final date = formatDate(balance.reportedAt);
    final report = balance.isEstimated ? 'Estimated · last reported $date' : 'Reported $date';
    return isCard ? 'Available · $report' : report;
  }
}

/// How much of the limit is used.
class _Meter extends StatelessWidget {
  const _Meter(this.part);

  final double part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 5,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0x38FFFFFF),
        borderRadius: BorderRadius.circular(3),
      ),
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: part),
        duration: const Duration(milliseconds: 900),
        curve: appCurve,
        builder: (_, value, _) => FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
          ),
        ),
      ),
    ),
  );
}

extension AccountTypeIcon on AccountType? {
  IconData get icon => switch (this) {
    AccountType.savings => AppIcons.bank,
    AccountType.creditCard => AppIcons.creditCard,
    AccountType.wallet => AppIcons.wallet,
    null => AppIcons.question,
  };
}

extension AccountLook on Account {
  /// Warm for credit, cool for savings. The key picks one, so an account keeps its colours.
  (Color, Color) get look {
    final looks = switch (type) {
      AccountType.savings => const [
        (Color(0xFF2F4FAE), Color(0xFF14214F)),
        (Color(0xFF127A78), Color(0xFF0A3238)),
        (Color(0xFF2B6C9E), Color(0xFF0F2D4A)),
      ],
      AccountType.creditCard => const [
        (Color(0xFFB94F2C), Color(0xFF5A1C1A)),
        (Color(0xFF9C2F55), Color(0xFF45132C)),
        (Color(0xFF8F5B1E), Color(0xFF3F230C)),
      ],
      AccountType.wallet || null => const [(Color(0xFF565B6B), Color(0xFF23252E))],
    };
    return looks[key.codeUnits.fold(0, (sum, unit) => sum + unit) % looks.length];
  }
}

import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../parsing/transaction_sms.dart';
import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_page.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../notice.dart';
import 'transaction_format.dart';
import 'transaction_list_controller.dart';

typedef _Messages = ({List<SmsMessage> inbox, List<SavedTransaction> saved});

/// What the app did with each recent message and why, for finding a missing payment. Doesn't show
/// the messages' text.
class RecentMessagesScreen extends StatefulWidget {
  const RecentMessagesScreen({
    super.key,
    required this.reader,
    required this.database,
    required this.controller,
  });

  final SmsReader reader;
  final AppDatabase database;
  final TransactionListController controller;

  @override
  State<RecentMessagesScreen> createState() => _RecentMessagesScreenState();
}

class _RecentMessagesScreenState extends State<RecentMessagesScreen> {
  late final _messages = _load();

  Future<_Messages> _load() async {
    await widget.controller.refresh();
    final inbox = await widget.reader.getMessages(limit: 100, offset: 0);
    final saved = await widget.database.transactionsFromSms([for (final sms in inbox) ?sms.id]);
    return (inbox: inbox, saved: saved);
  }

  int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

  String _outcome(SmsMessage sms, List<SavedTransaction> saved) {
    // Android can reuse an id, and the database keeps times to the second.
    final row = saved
        .where((t) => t.smsId == sms.id && _seconds(t.receivedAt) == _seconds(sms.receivedAt))
        .firstOrNull;
    if (row != null) {
      final what = '${row.signedAmount} on ${formatDate(row.occurredAt)}';
      if (row.duplicateOf != null) return 'Duplicate: $what repeats another payment';
      final isShown = widget.controller.filteredTransactions.any((t) => t.id == row.id);
      return isShown ? 'Added: $what' : 'Added: $what, but hidden by the account filter';
    }
    final skipped = whySkipped(sms.sender, sms.body);
    if (skipped == null) {
      final error = widget.controller.importError;
      return 'Looks like a payment, but wasn’t added${error == null ? '' : '. Error: $error'}';
    }
    final word = skipped.word == null ? '' : ' (“${skipped.word}”)';
    return switch (skipped.reason) {
      SkipReason.otp => 'Skipped: one-time code',
      SkipReason.person => 'Skipped: from a phone number, not a bank',
      SkipReason.noAmount => 'Skipped: no amount found',
      SkipReason.notCompleted => 'Skipped: doesn’t say that money moved',
      SkipReason.reminder => 'Skipped: looks like a reminder$word',
      SkipReason.advert => 'Skipped: looks like an advert$word',
      SkipReason.noAccount => 'Skipped: no bank, card or UPI mentioned',
    };
  }

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final soft = AppText.body.copyWith(color: AppColors.of(context).soft);
    return AppPage(
      bar: const PageBar(),
      body: FutureBuilder(
        future: _messages,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Notice(
              title: 'Couldn’t read your messages',
              text: 'Check that SMS access is still allowed, then open this page again.',
            );
          }
          final data = snapshot.data;
          if (data == null) return const SizedBox.shrink();
          final (:inbox, :saved) = data;
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, safe.top + pageTopUnderBar, 16, safe.bottom + 24),
            itemCount: inbox.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PageTitle('Missing a payment?'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
                      child: Text(
                        inbox.isEmpty
                            ? 'Android gave the app no messages.'
                            : 'What the app did with the last ${inbox.length} messages in your SMS '
                                  'inbox. If one isn’t here, Android didn’t give it to the app. '
                                  'Chat (RCS) messages are never here.',
                        style: soft,
                      ),
                    ),
                  ],
                );
              }
              final sms = inbox[index - 1];
              final outcome = _outcome(sms, saved);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Glass(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: AppRow(
                    leading: IconOrb(
                      outcome.startsWith('Added')
                          ? AppIcons.checkBold
                          : outcome.startsWith('Looks')
                          ? AppIcons.warningCircle
                          : AppIcons.prohibitBold,
                    ),
                    title: sms.sender.isEmpty ? 'Unknown sender' : sms.sender,
                    subtitle: '$outcome\n${formatDateTime(sms.receivedAt)}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

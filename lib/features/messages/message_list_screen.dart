import 'package:material_ui/material_ui.dart';

import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';
import 'message_list_controller.dart';

class MessageListScreen extends StatefulWidget {
  const MessageListScreen({super.key, required this.reader});

  final SmsReader reader;

  @override
  State<MessageListScreen> createState() => _MessageListScreenState();
}

class _MessageListScreenState extends State<MessageListScreen> {
  late final _controller = MessageListController(widget.reader);
  late final _lifecycle = AppLifecycleListener(onResume: _controller.reload);

  @override
  void initState() {
    super.initState();
    _lifecycle; // Starts listening.
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction messages')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => switch (_controller.status) {
          MessageListStatus.loading => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading messages'),
          ),
          MessageListStatus.error => _Notice(
            title: 'Couldn’t read your messages',
            text: 'Check that SMS access is still allowed, then try again.',
            action: FilledButton(onPressed: _controller.retry, child: const Text('Try again')),
          ),
          MessageListStatus.ready => RefreshIndicator(
            onRefresh: _controller.reload,
            child: _controller.messages.isEmpty ? const _EmptyList() : _buildList(),
          ),
        },
      ),
    );
  }

  Widget _buildList() {
    final messages = _controller.messages;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
      itemCount: messages.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == messages.length - 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _controller.loadMore();
          });
        }
        return _MessageRow(messages[index]);
      },
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.sms);

  final SmsMessage sms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  sms.sender,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                formatReceivedAt(sms.receivedAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Text(sms.body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// Fills the screen but still scrolls, so pull to refresh works.
class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Notice(
            title: 'No transaction messages yet',
            text:
                'Alerts from your bank, cards, wallets, UPI and FASTag will appear here. '
                'Pull down to check again.',
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.title, required this.text, this.action});

  final String title;
  final String text;
  final Widget? action;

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
            ?action,
          ],
        ),
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// For example "5 Jan 2026, 3:04 pm".
String formatReceivedAt(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour < 12 ? 'am' : 'pm';
  return '${time.day} ${_months[time.month - 1]} ${time.year}, $hour:$minute $period';
}

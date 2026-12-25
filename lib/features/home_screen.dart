import 'package:material_ui/material_ui.dart';

import '../categories/category_suggester.dart';
import '../data/app_database.dart';
import '../sms/sms_reader.dart';
import 'accounts/accounts_screen.dart';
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
  });

  final SmsReader reader;
  final AppDatabase database;
  final Future<CategorySuggester> Function() loadSuggester;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TransactionListController _controller;
  late final AppLifecycleListener _lifecycle;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _controller = TransactionListController(widget.reader, widget.database, widget.loadSuggester);
    _lifecycle = AppLifecycleListener(onResume: _controller.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: [
        OverviewScreen(reader: widget.reader, database: widget.database, controller: _controller),
        TransactionListScreen(
          reader: widget.reader,
          database: widget.database,
          controller: _controller,
        ),
        AccountsScreen(reader: widget.reader, database: widget.database, controller: _controller),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (tab) => setState(() => _tab = tab),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Overview'),
        NavigationDestination(icon: Icon(Icons.list), label: 'Transactions'),
        NavigationDestination(icon: Icon(Icons.account_balance), label: 'Accounts'),
      ],
    ),
  );
}

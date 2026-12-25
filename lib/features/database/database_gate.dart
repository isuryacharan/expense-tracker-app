import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../notice.dart';

/// Opens the database, then shows what [builder] returns. Closes it again when removed.
class DatabaseGate extends StatefulWidget {
  const DatabaseGate({
    super.key,
    required this.openDatabase,
    required this.deleteDatabase,
    required this.builder,
  });

  final Future<AppDatabase> Function() openDatabase;
  final Future<void> Function() deleteDatabase;
  final Widget Function(AppDatabase database) builder;

  @override
  State<DatabaseGate> createState() => _DatabaseGateState();
}

class _DatabaseGateState extends State<DatabaseGate> {
  AppDatabase? _database;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void dispose() {
    unawaited(_database?.close());
    super.dispose();
  }

  Future<void> _open() async {
    AppDatabase? database;
    try {
      database = await widget.openDatabase();
      // The file is only opened, and the key only checked, on the first query.
      await database.importState();
    } catch (_) {
      // Not only Exceptions: a wrong key or a bad build can surface as an Error.
      await database?.close();
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return database.close();
    setState(() => _database = database);
  }

  Future<void> _retry() {
    setState(() => _failed = false);
    return _open();
  }

  Future<void> _startAgain() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete saved transactions?'),
        content: const Text(
          'This can’t be undone. The app will then read your SMS inbox again. Cash entries, your '
          'category choices and transactions from messages you have deleted won’t come back.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.deleteDatabase();
    if (mounted) await _retry();
  }

  @override
  Widget build(BuildContext context) {
    final database = _database;
    if (database != null) return widget.builder(database);
    if (!_failed) return const Scaffold();
    return Scaffold(
      body: Notice(
        title: 'Couldn’t open your saved transactions',
        text: 'Try again first. If it keeps happening, delete them and read your messages again.',
        actions: [
          FilledButton(onPressed: _retry, child: const Text('Try again')),
          TextButton(onPressed: _startAgain, child: const Text('Delete and start again')),
        ],
      ),
    );
  }
}

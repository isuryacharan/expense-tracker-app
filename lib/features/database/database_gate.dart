import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/app_database.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_page.dart';
import '../../ui/app_sheet.dart';
import '../../ui/glass.dart';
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
    final confirmed = await confirm(
      context,
      title: 'Delete saved transactions?',
      text:
          'This can’t be undone. The app will then read your SMS inbox again. Cash entries, your '
          'category choices and transactions from messages you have deleted won’t come back.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await widget.deleteDatabase();
    if (mounted) await _retry();
  }

  @override
  Widget build(BuildContext context) {
    final database = _database;
    if (database != null) return widget.builder(database);
    if (!_failed) return const AppPage(ground: Ground.overview, body: SizedBox());
    return AppPage(
      ground: Ground.overview,
      body: Notice(
        title: 'Couldn’t open your saved transactions',
        text: 'Try again first. If it keeps happening, delete them and read your messages again.',
        actions: [
          PillButton('Try again', isFilled: true, onPressed: _retry),
          PillButton('Delete and start again', onPressed: _startAgain),
        ],
      ),
    );
  }
}

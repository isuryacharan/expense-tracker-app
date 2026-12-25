import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'categories/category_suggester.dart';
import 'data/app_database.dart';
import 'data/encrypted_database.dart';
import 'features/database/database_gate.dart';
import 'features/home_screen.dart';
import 'features/permission/permission_gate.dart';
import 'sms/sms_reader.dart';
import 'ui/app_theme.dart';
import 'ui/bubble_painting.dart';
import 'ui/springs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(loadBubbleShader());
  runApp(
    ExpenseTrackerApp(
      reader: AndroidSmsReader(),
      openDatabase: openAppDatabase,
      deleteDatabase: deleteAppDatabase,
      loadSuggester: OnDeviceSuggester.load,
    ),
  );
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({
    super.key,
    required this.reader,
    required this.openDatabase,
    required this.deleteDatabase,
    required this.loadSuggester,
  });

  final SmsReader reader;
  final Future<AppDatabase> Function() openDatabase;
  final Future<void> Function() deleteDatabase;
  final Future<CategorySuggester> Function() loadSuggester;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      scrollBehavior: const BouncingScroll(),
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      home: PermissionGate(
        reader: reader,
        child: DatabaseGate(
          openDatabase: openDatabase,
          deleteDatabase: deleteDatabase,
          builder: (database) =>
              HomeScreen(reader: reader, database: database, loadSuggester: loadSuggester),
        ),
      ),
    );
  }
}

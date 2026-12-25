import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'data/encrypted_database.dart';
import 'features/database/database_gate.dart';
import 'features/permission/permission_gate.dart';
import 'features/transactions/transaction_list_screen.dart';
import 'sms/sms_reader.dart';

void main() => runApp(
  ExpenseTrackerApp(
    reader: AndroidSmsReader(),
    openDatabase: openAppDatabase,
    deleteDatabase: deleteAppDatabase,
  ),
);

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({
    super.key,
    required this.reader,
    required this.openDatabase,
    required this.deleteDatabase,
  });

  final SmsReader reader;
  final Future<AppDatabase> Function() openDatabase;
  final Future<void> Function() deleteDatabase;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: PermissionGate(
        reader: reader,
        child: DatabaseGate(
          openDatabase: openDatabase,
          deleteDatabase: deleteDatabase,
          builder: (database) => TransactionListScreen(reader: reader, database: database),
        ),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5FBF), brightness: brightness),
  );
}

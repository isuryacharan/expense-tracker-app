import 'package:material_ui/material_ui.dart';

import 'features/messages/message_list_screen.dart';
import 'features/permission/permission_gate.dart';
import 'sms/sms_reader.dart';

void main() => runApp(ExpenseTrackerApp(reader: AndroidSmsReader()));

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key, required this.reader});

  final SmsReader reader;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: PermissionGate(
        reader: reader,
        child: MessageListScreen(reader: reader),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F5FBF), brightness: brightness),
  );
}

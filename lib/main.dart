import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:material_ui/material_ui.dart';

import 'categories/category_suggester.dart';
import 'data/app_database.dart';
import 'data/encrypted_database.dart';
import 'features/database/database_gate.dart';
import 'features/home_screen.dart';
import 'features/notifications/notification_controller.dart';
import 'features/permission/permission_gate.dart';
import 'features/transactions/transaction_list_controller.dart';
import 'notifications/spending_notifications.dart';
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
      openDatabase: () async => (await openAppDatabase())!,
      deleteDatabase: deleteAppDatabase,
      loadSuggester: OnDeviceSuggester.load,
      notifications: AndroidSpendingNotifications(),
    ),
  );
}

/// Updates the notifications while the app is closed. SpendingUpdate.kt starts it without a screen.
@pragma('vm:entry-point')
Future<void> backgroundMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final notifications = AndroidSpendingNotifications();
  final reader = AndroidSmsReader();
  try {
    final request = await notifications.takeWork();
    // Only the app itself creates the database.
    final database = await openAppDatabase(mayCreate: false);
    if (database == null) return;
    TransactionListController? controller;
    try {
      if (request.smsArrivedAt case final time?) await waitForSms(reader, time);
      controller = TransactionListController(reader, database, OnDeviceSuggester.load);
      await updateNotifications(controller, notifications, request);
    } finally {
      controller?.dispose();
      await database.close();
    }
  } on Object {
    // The next message or report tries again. Errors aren't logged, because they could quote data.
  } finally {
    await notifications.finishWork();
  }
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({
    super.key,
    required this.reader,
    required this.openDatabase,
    required this.deleteDatabase,
    required this.loadSuggester,
    required this.notifications,
  });

  final SmsReader reader;
  final Future<AppDatabase> Function() openDatabase;
  final Future<void> Function() deleteDatabase;
  final Future<CategorySuggester> Function() loadSuggester;
  final SpendingNotifications notifications;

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
          builder: (database) => HomeScreen(
            reader: reader,
            database: database,
            loadSuggester: loadSuggester,
            notifications: notifications,
          ),
        ),
      ),
    );
  }
}

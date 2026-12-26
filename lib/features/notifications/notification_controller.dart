import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../notifications/spending_notifications.dart';
import '../../sms/sms_reader.dart';
import '../transactions/transaction_list_controller.dart';
import 'spending_text.dart';

/// Keeps the notifications and the widget in step with the transactions while the app is open.
class NotificationController extends ChangeNotifier {
  NotificationController(this._notifications, this._transactions) {
    _transactions.addListener(_scheduleToday);
    unawaited(_start());
  }

  final SpendingNotifications _notifications;
  final TransactionListController _transactions;
  Timer? _timer;
  NotificationText? _shown;
  String? _shownWidget;
  bool _disposed = false;

  NotificationSettings settings = const NotificationSettings();

  bool get showsToday => settings.isAllowed && settings.showsToday;
  bool get sendsReport => settings.isAllowed && settings.sendsReport;

  Future<void> _start() async {
    await _notifications.listen((request) async {
      await updateNotifications(_transactions, _notifications, request);
      // The reason can be a new widget.
      await reload();
    });
    await reload();
    // The report is on from the start, so ask once.
    if (_disposed || settings.isAllowed || settings.wasAsked) return;
    await _notifications.save(settings.copyWith(wasAsked: true));
    await _notifications.requestPermission();
    await reload();
  }

  /// Also picks up a permission that changed in Android's settings.
  Future<void> reload() async {
    final settings = await _notifications.settings();
    if (_disposed) return;
    this.settings = settings;
    notifyListeners();
    _scheduleToday();
  }

  Future<void> setShowsToday(bool isOn) => _change(settings.copyWith(showsToday: isOn), isOn);

  Future<void> setSendsReport(bool isOn) => _change(settings.copyWith(sendsReport: isOn), isOn);

  Future<void> setReportHour(int hour) => _change(settings.copyWith(reportHour: hour), true);

  Future<void> addWidget() => _notifications.addWidget();

  Future<void> _change(NotificationSettings changed, bool needsPermission) async {
    await _notifications.save(changed);
    if (needsPermission && !settings.isAllowed) await _notifications.requestPermission();
    await reload();
  }

  /// One import changes the transactions several times in a row.
  void _scheduleToday() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _showToday);
  }

  void _showToday() {
    final transactions = _transactions.transactions;
    if (transactions == null || _transactions.isFirstImport) return;
    final text = showsToday
        ? todayText(transactions, _transactions.categoryOf, DateTime.now())
        : null;
    if (text != _shown) {
      _shown = text;
      unawaited(_notifications.showToday(text));
    }
    if (!settings.hasWidget) return;
    final widget = widgetContent(transactions, _transactions.categoryOf, DateTime.now());
    if ('${widget.toMap()}' == _shownWidget) return;
    _shownWidget = '${widget.toMap()}';
    unawaited(_notifications.showWidget(widget));
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _transactions.removeListener(_scheduleToday);
    unawaited(_notifications.stopListening());
    super.dispose();
  }
}

/// Imports what is new, then shows what [request] asks for.
Future<void> updateNotifications(
  TransactionListController controller,
  SpendingNotifications notifications,
  UpdateRequest request,
) async {
  await controller.catchUp();
  final transactions = controller.transactions!;
  final now = DateTime.now();
  final settings = await notifications.settings();
  if (settings.showsToday) {
    await notifications.showToday(todayText(transactions, controller.categoryOf, now));
  }
  if (settings.hasWidget) {
    await notifications.showWidget(widgetContent(transactions, controller.categoryOf, now));
  }
  if (request.reportDay case final day?) {
    await notifications.showReport(reportText(transactions, controller.categoryOf, day, now));
  }
}

/// Android tells us about a message before the SMS app has saved it.
Future<void> waitForSms(SmsReader reader, DateTime arrivedAt) async {
  for (var i = 0; i < 12; i++) {
    final latest = await reader.getMessages(limit: 1, offset: 0);
    if (latest.isNotEmpty &&
        !latest.first.receivedAt.isBefore(arrivedAt.subtract(const Duration(seconds: 3)))) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}

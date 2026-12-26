import 'package:expense_tracker/notifications/spending_notifications.dart';

/// For builds with made-up messages, which must not show amounts outside the app.
class NoNotifications implements SpendingNotifications {
  @override
  Future<NotificationSettings> settings() async =>
      const NotificationSettings(wasAsked: true, hasWidget: true);
  @override
  Future<void> save(NotificationSettings settings) async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> showToday(NotificationText? text) async {}
  @override
  Future<void> showReport(NotificationText text) async {}
  @override
  Future<void> showWidget(WidgetContent content) async {}
  @override
  Future<void> addWidget() async {}
  @override
  Future<void> listen(Future<void> Function(UpdateRequest request) onUpdate) async {}
  @override
  Future<void> stopListening() async {}
}

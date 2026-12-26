import 'package:expense_tracker/notifications/spending_notifications.dart';

class FakeNotifications implements SpendingNotifications {
  NotificationSettings saved = const NotificationSettings();

  /// The owner's answer when Android asks.
  bool isGranted = true;
  bool _isAllowed = false;
  int requests = 0;
  NotificationText? today;
  NotificationText? report;
  WidgetContent? widget;
  Future<void> Function(UpdateRequest request)? onUpdate;

  @override
  Future<NotificationSettings> settings() async => saved.copyWith(isAllowed: _isAllowed);

  @override
  Future<void> save(NotificationSettings settings) async => saved = settings;

  @override
  Future<void> requestPermission() async {
    requests++;
    _isAllowed = isGranted;
  }

  @override
  Future<void> showToday(NotificationText? text) async => today = text;

  @override
  Future<void> showReport(NotificationText text) async => report = text;

  @override
  Future<void> showWidget(WidgetContent content) async => widget = content;

  @override
  Future<void> addWidget() async => saved = saved.copyWith(hasWidget: true);

  @override
  Future<void> listen(Future<void> Function(UpdateRequest request) onUpdate) async =>
      this.onUpdate = onUpdate;

  @override
  Future<void> stopListening() async => onUpdate = null;
}

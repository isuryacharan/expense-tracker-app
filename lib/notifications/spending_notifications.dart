import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

typedef NotificationText = ({String title, String text});

/// What the home screen widget shows.
class WidgetContent {
  const WidgetContent({required this.amount, required this.month, required this.bubbles});

  final String amount;
  final String month;

  /// One for each category, the largest first. [icon] is a code point in the filled icon font.
  final List<({int color, bool isClear, int icon, int weight})> bubbles;

  Map<String, Object> toMap() => {
    'amount': amount,
    'month': month,
    'bubbles': [
      for (final bubble in bubbles)
        {
          'color': bubble.color,
          'isClear': bubble.isClear,
          'icon': bubble.icon,
          'weight': bubble.weight,
        },
    ],
  };
}

/// What the owner wants to be told. Kept on the Kotlin side, which needs it while the app is closed.
class NotificationSettings {
  const NotificationSettings({
    this.showsToday = false,
    this.sendsReport = true,
    this.reportHour = 22,
    this.isAllowed = false,
    this.wasAsked = false,
    this.hasWidget = false,
    this.canAddWidget = false,
  });

  /// A fixed notification with today's spending.
  final bool showsToday;

  /// A notification at [reportHour] about the whole day.
  final bool sendsReport;
  final int reportHour;

  /// Whether Android lets the app show notifications.
  final bool isAllowed;
  final bool wasAsked;

  /// Whether the widget is on a home screen, and whether the app can offer to put it there.
  final bool hasWidget;
  final bool canAddWidget;

  NotificationSettings copyWith({
    bool? showsToday,
    bool? sendsReport,
    int? reportHour,
    bool? isAllowed,
    bool? wasAsked,
    bool? hasWidget,
  }) => NotificationSettings(
    showsToday: showsToday ?? this.showsToday,
    sendsReport: sendsReport ?? this.sendsReport,
    reportHour: reportHour ?? this.reportHour,
    isAllowed: isAllowed ?? this.isAllowed,
    wasAsked: wasAsked ?? this.wasAsked,
    hasWidget: hasWidget ?? this.hasWidget,
    canAddWidget: canAddWidget,
  );
}

/// Why Android woke the app.
typedef UpdateRequest = ({
  /// The day to report on, or null when only today's spending needs an update.
  DateTime? reportDay,

  /// When a message arrived that the inbox may not have saved yet.
  DateTime? smsArrivedAt,
});

/// The app's only access to notifications and the widget. The Kotlin side is `SpendingNotifications.kt`.
abstract interface class SpendingNotifications {
  Future<NotificationSettings> settings();
  Future<void> save(NotificationSettings settings);

  /// Opens the app's settings when Android no longer asks.
  Future<void> requestPermission();

  /// Null takes it away.
  Future<void> showToday(NotificationText? text);
  Future<void> showReport(NotificationText text);
  Future<void> showWidget(WidgetContent content);

  /// Android asks the owner where to put it.
  Future<void> addWidget();

  /// Until [stopListening], [onUpdate] replaces the work that would otherwise run in the background.
  Future<void> listen(Future<void> Function(UpdateRequest request) onUpdate);
  Future<void> stopListening();
}

class AndroidSpendingNotifications implements SpendingNotifications {
  static const _channel = MethodChannel('expense_tracker/notifications');

  @override
  Future<NotificationSettings> settings() async {
    final saved = (await _channel.invokeMapMethod<String, Object?>('settings'))!;
    return NotificationSettings(
      showsToday: saved['showsToday']! as bool,
      sendsReport: saved['sendsReport']! as bool,
      reportHour: saved['reportHour']! as int,
      isAllowed: saved['isAllowed']! as bool,
      wasAsked: saved['wasAsked']! as bool,
      hasWidget: saved['hasWidget']! as bool,
      canAddWidget: saved['canAddWidget']! as bool,
    );
  }

  @override
  Future<void> save(NotificationSettings settings) => _channel.invokeMethod('save', {
    'showsToday': settings.showsToday,
    'sendsReport': settings.sendsReport,
    'reportHour': settings.reportHour,
    'wasAsked': settings.wasAsked,
  });

  @override
  Future<void> requestPermission() async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied) await openAppSettings();
  }

  @override
  Future<void> showToday(NotificationText? text) =>
      _channel.invokeMethod('showToday', _toMap(text));

  @override
  Future<void> showReport(NotificationText text) =>
      _channel.invokeMethod('showReport', _toMap(text));

  @override
  Future<void> showWidget(WidgetContent content) =>
      _channel.invokeMethod('showWidget', content.toMap());

  @override
  Future<void> addWidget() => _channel.invokeMethod('addWidget');

  static Map<String, String>? _toMap(NotificationText? text) =>
      text == null ? null : {'title': text.title, 'text': text.text};

  @override
  Future<void> listen(Future<void> Function(UpdateRequest request) onUpdate) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'update') await onUpdate(_toRequest(call.arguments as Map));
    });
    return _channel.invokeMethod('listen', true);
  }

  @override
  Future<void> stopListening() async {
    await _channel.invokeMethod('listen', false);
    _channel.setMethodCallHandler(null);
  }

  /// For the background: what to do, and that it is done.
  Future<UpdateRequest> takeWork() async =>
      _toRequest((await _channel.invokeMapMethod<Object?, Object?>('takeWork'))!);
  Future<void> finishWork() => _channel.invokeMethod('finishWork');

  static UpdateRequest _toRequest(Map<Object?, Object?> map) {
    DateTime? time(String key) {
      final milliseconds = map[key] as int?;
      return milliseconds == null ? null : DateTime.fromMillisecondsSinceEpoch(milliseconds);
    }

    return (reportDay: time('reportDayMs'), smsArrivedAt: time('smsArrivedMs'));
  }
}

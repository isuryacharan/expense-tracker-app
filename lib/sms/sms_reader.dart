import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as permissions show openAppSettings;
import 'package:permission_handler/permission_handler.dart' hide openAppSettings;

import 'sms_message.dart';

enum SmsPermission {
  granted,

  /// Android will show its dialog again if we ask.
  denied,

  /// Android no longer shows the dialog, so the user has to use app settings.
  blocked,
}

/// The app's only access to SMS. The Kotlin side of [AndroidSmsReader] is in `android/app/src/main/kotlin`.
abstract interface class SmsReader {
  Future<bool> hasPermission();
  Future<SmsPermission> requestPermission();
  Future<void> openAppSettings();

  /// Reads inbox messages received at or after [since], newest first. [limit] is 1 to 1000.
  Future<List<SmsMessage>> getMessages({DateTime? since, required int limit, required int offset});

  /// Reads one inbox message, or null when it was deleted.
  Future<SmsMessage?> getMessage(String id);

  /// New messages while the app is running. The parts of a long message arrive joined.
  Stream<SmsMessage> get incoming;
}

class AndroidSmsReader implements SmsReader {
  static const _methods = MethodChannel('expense_tracker/sms');
  static const _events = EventChannel('expense_tracker/sms_received');

  @override
  Future<bool> hasPermission() => Permission.sms.isGranted;

  @override
  Future<SmsPermission> requestPermission() async {
    final status = await Permission.sms.request();
    if (status.isGranted) return SmsPermission.granted;
    return status.isPermanentlyDenied ? SmsPermission.blocked : SmsPermission.denied;
  }

  @override
  Future<void> openAppSettings() => permissions.openAppSettings();

  @override
  Future<List<SmsMessage>> getMessages({
    DateTime? since,
    required int limit,
    required int offset,
  }) async {
    final rows = await _methods.invokeListMethod<Map<Object?, Object?>>('getMessages', {
      'sinceMs': since?.millisecondsSinceEpoch ?? 0,
      'limit': limit,
      'offset': offset,
    });
    return rows!.map(SmsMessage.fromMap).toList();
  }

  @override
  Future<SmsMessage?> getMessage(String id) async {
    final row = await _methods.invokeMapMethod<Object?, Object?>('getMessage', {'id': id});
    return row == null ? null : SmsMessage.fromMap(row);
  }

  @override
  Stream<SmsMessage> get incoming => _events.receiveBroadcastStream().map(
    (event) => SmsMessage.fromMap(event as Map<Object?, Object?>),
  );
}

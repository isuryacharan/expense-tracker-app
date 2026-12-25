class SmsMessage {
  const SmsMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.receivedAt,
  });

  factory SmsMessage.fromMap(Map<Object?, Object?> map) => SmsMessage(
    id: map['id'] as String?,
    sender: map['sender']! as String,
    body: map['body']! as String,
    receivedAt: DateTime.fromMillisecondsSinceEpoch(map['timestampMs']! as int),
  );

  /// Row id in the phone's SMS inbox. Null for a message that just arrived, because the inbox may
  /// not have saved it yet.
  final String? id;
  final String sender;
  final String body;

  /// When the phone received the message.
  final DateTime receivedAt;
}

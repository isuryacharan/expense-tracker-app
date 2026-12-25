import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../parsing/transaction_sms.dart';
import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';

enum MessageListStatus { loading, ready, error }

/// Likely transaction messages, newest first. Kept in memory only.
class MessageListController extends ChangeNotifier {
  MessageListController(this._reader) {
    _incoming = _reader.incoming.listen(_addIncoming);
    unawaited(reload());
  }

  static const _batchSize = 300;
  static const _minResults = 25;

  final SmsReader _reader;
  late final StreamSubscription<SmsMessage> _incoming;

  MessageListStatus status = MessageListStatus.loading;
  List<SmsMessage> messages = const [];

  /// Where the next page starts in the inbox, or null when there is nothing older.
  int? _nextOffset;
  bool _loadingMore = false;
  bool _disposed = false;

  /// Goes up on every reload, so results from an older request can be ignored.
  int _generation = 0;

  Future<void> reload() async {
    final generation = ++_generation;
    await _load(0, generation, (page) => messages = page);
  }

  Future<void> retry() {
    status = MessageListStatus.loading;
    notifyListeners();
    return reload();
  }

  Future<void> loadMore() async {
    final offset = _nextOffset;
    if (offset == null || _loadingMore) return;
    _loadingMore = true;
    await _load(offset, _generation, (page) {
      // New arrivals shift offsets, so the same message can be read twice.
      final seen = messages.map((sms) => sms.id).toSet();
      messages = [...messages, ...page.where((sms) => !seen.contains(sms.id))];
    });
    _loadingMore = false;
  }

  Future<void> _load(int offset, int generation, void Function(List<SmsMessage>) apply) async {
    try {
      final (page, nextOffset) = await _readPage(offset);
      if (_disposed || generation != _generation) return;
      apply(page);
      _nextOffset = nextOffset;
      status = MessageListStatus.ready;
    } on Exception {
      if (_disposed || generation != _generation) return;
      status = MessageListStatus.error;
    }
    notifyListeners();
  }

  /// Reads the inbox in batches until it has a screenful of transactions or reaches the end.
  Future<(List<SmsMessage>, int?)> _readPage(int startOffset) async {
    final page = <SmsMessage>[];
    var offset = startOffset;
    while (page.length < _minResults) {
      final batch = await _reader.getMessages(limit: _batchSize, offset: offset);
      page.addAll(batch.where((sms) => isLikelyTransactionSms(sms.sender, sms.body)));
      if (batch.length < _batchSize) return (page, null);
      offset += batch.length;
    }
    return (page, offset);
  }

  void _addIncoming(SmsMessage sms) {
    if (!isLikelyTransactionSms(sms.sender, sms.body)) return;
    // The next reload replaces this with the inbox copy.
    messages = [sms, ...messages];
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_incoming.cancel());
    super.dispose();
  }
}

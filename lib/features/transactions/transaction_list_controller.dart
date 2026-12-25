import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../data/app_database.dart';
import '../../data/sms_importer.dart';
import '../../parsing/categorise.dart';
import '../../parsing/transaction_sms.dart';
import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';
import 'category_picker.dart';
import 'transaction_format.dart';

/// Uncategorised payments to one merchant, newest first. Without a merchant name, a payment is a
/// group of its own.
class UnsortedGroup {
  UnsortedGroup(this.merchantKey, this.transactions);

  final String? merchantKey;
  final List<SavedTransaction> transactions;

  String get title => transactions.first.title;
}

/// The saved transactions, kept up to date with the SMS inbox.
class TransactionListController extends ChangeNotifier {
  TransactionListController(this._reader, this._database)
    : _importer = SmsImporter(_reader, _database) {
    _saved = _database.watchTransactions().listen((rows) {
      transactions = rows;
      _categorise();
    });
    _choices = _database.watchMerchantCategories().listen((choices) {
      _merchantChoices = choices;
      _categorise();
    });
    _incoming = _reader.incoming.listen(_importIncoming);
    unawaited(refresh());
  }

  final SmsReader _reader;
  final AppDatabase _database;
  final SmsImporter _importer;
  late final StreamSubscription<List<SavedTransaction>> _saved;
  late final StreamSubscription<Map<String, Category>> _choices;
  late final StreamSubscription<SmsMessage> _incoming;
  Map<String, Category>? _merchantChoices;
  Map<int, Category> _categories = const {};
  bool _disposed = false;

  /// Null until the database has answered.
  List<SavedTransaction>? transactions;

  /// Most frequent merchants first.
  List<UnsortedGroup> toSort = const [];

  Category? categoryOf(SavedTransaction transaction) => _categories[transaction.id];

  /// What a cash entry with this description gets when the owner doesn't choose.
  Category? suggestCategory(String description) =>
      automaticCategory(description, _merchantChoices ?? const {});

  Future<void> setCategory(SavedTransaction transaction, CategoryChoice choice) {
    final key = merchantKey(transaction.merchant);
    return key == null || choice.onlyThisOne
        ? _database.setOwnCategory(transaction.id, choice.category)
        : _database.setMerchantCategory(key, choice.category, transactionId: transaction.id);
  }

  Future<void> sortGroup(UnsortedGroup group, Category category) =>
      setCategory(group.transactions.first, (category: category, onlyThisOne: false));

  void _categorise() {
    final transactions = this.transactions;
    final choices = _merchantChoices;
    if (transactions == null || choices == null) return;
    _categories = chooseCategories(
      transactions.map(
        (t) => (
          id: t.id,
          direction: t.direction,
          kind: t.kind,
          isSelfTransfer: t.isSelfTransfer,
          relatedTo: t.relatedTo,
          merchant: t.merchant,
          ownCategory: t.ownCategory,
          wordingCategory: t.wordingCategory,
        ),
      ),
      choices,
    );

    final groups = <Object, UnsortedGroup>{};
    for (final t in transactions) {
      if (!t.needsCategory || _categories.containsKey(t.id)) continue;
      final key = merchantKey(t.merchant);
      groups.putIfAbsent(key ?? t.id, () => UnsortedGroup(key, [])).transactions.add(t);
    }
    // Groups start in list order, so equal sizes stay newest first.
    final sorted = groups.values.indexed.toList()
      ..sort((a, b) {
        final byCount = b.$2.transactions.length.compareTo(a.$2.transactions.length);
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    toSort = [for (final (_, group) in sorted) group];
    notifyListeners();
  }

  /// True until the first import of this session ends.
  bool isFirstImport = true;
  bool importFailed = false;

  Future<void> refresh() async {
    try {
      await _importer.import();
      importFailed = false;
    } on Exception {
      importFailed = true;
    }
    if (_disposed) return;
    isFirstImport = false;
    notifyListeners();
  }

  /// Android tells us about a message before the SMS app has saved it, so wait for the inbox copy.
  Future<void> _importIncoming(SmsMessage sms) async {
    if (!isLikelyTransactionSms(sms.sender, sms.body)) return;
    for (final milliseconds in const [300, 700, 1500, 3000]) {
      await Future<void>.delayed(Duration(milliseconds: milliseconds));
      if (_disposed) return;
      try {
        final latest = await _reader.getMessages(limit: 10, offset: 0);
        if (latest.any((saved) => saved.body == sms.body)) break;
      } on Exception {
        break; // The refresh below reports the problem.
      }
    }
    if (!_disposed) await refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_saved.cancel());
    unawaited(_choices.cancel());
    unawaited(_incoming.cancel());
    super.dispose();
  }
}

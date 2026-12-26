import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/services.dart' show PlatformException;

import '../../categories/category_model.dart';
import '../../categories/category_suggester.dart';
import '../../data/account_events.dart';
import '../../data/app_database.dart';
import '../../data/sms_importer.dart';
import '../../parsing/accounts.dart';
import '../../parsing/categorise.dart';
import '../../parsing/parse_transaction.dart';
import '../../parsing/transaction_sms.dart';
import '../../sms/sms_message.dart';
import '../../sms/sms_reader.dart';
import 'category_picker.dart';
import 'transaction_format.dart';

/// The filter for cash entries, which have no account.
const cashFilter = 'cash';

enum SuggesterState { loading, ready, unavailable }

/// Payments to one merchant that the owner hasn't sorted, newest first. Without a merchant name, a
/// payment is a group of its own.
class UnsortedGroup {
  UnsortedGroup(this.merchantKey, this.transactions, this.suggestion);

  final String? merchantKey;
  final List<SavedTransaction> transactions;
  final Suggestion? suggestion;

  /// The category that these payments have until the owner decides. Null when the app must ask.
  Category? get suggested => suggestion?.sure;

  String get title => transactions.first.title;
}

/// The saved transactions, kept up to date with the SMS inbox.
class TransactionListController extends ChangeNotifier {
  TransactionListController(this._reader, this._database, this._loadSuggester)
    : _importer = SmsImporter(_reader, _database) {
    _saved = _database.watchTransactions().listen((rows) {
      transactions = rows;
      _updateAccounts();
      _update();
    });
    _duplicates = _database.watchDuplicates().listen((rows) {
      if (rows.isEmpty && _duplicateRows.isEmpty) return;
      _duplicateRows = rows;
      _updateAccounts();
      notifyListeners();
    });
    _balances = _database.watchBalanceReports().listen((rows) {
      if (rows.isEmpty && _balanceRows.isEmpty) return;
      _balanceRows = rows;
      _updateAccounts();
      notifyListeners();
    });
    _accountSettings = _database.watchAccountChoices().listen((choices) {
      if (choices.isEmpty && _accountChoices.isEmpty) return;
      _accountChoices = choices;
      _updateAccounts();
      notifyListeners();
    });
    _choices = _database.watchMerchantCategories().listen((choices) {
      _merchantChoices = choices;
      _update();
    });
    _incoming = _reader.incoming.listen(_importIncoming);
    unawaited(refresh());
  }

  final SmsReader _reader;
  final AppDatabase _database;
  final Future<CategorySuggester> Function() _loadSuggester;
  final SmsImporter _importer;
  late final StreamSubscription<List<SavedTransaction>> _saved;
  late final StreamSubscription<Map<String, Category>> _choices;
  late final StreamSubscription<SmsMessage> _incoming;
  late final StreamSubscription<List<SavedTransaction>> _duplicates;
  late final StreamSubscription<List<BalanceReport>> _balances;
  late final StreamSubscription<Map<String, AccountChoices>> _accountSettings;
  List<SavedTransaction> _duplicateRows = const [];
  List<BalanceReport> _balanceRows = const [];
  Map<String, AccountChoices> _accountChoices = const {};
  Map<int, String> _accountKeys = const {};
  Map<String, Category>? _merchantChoices;
  Map<int, Category> _categories = const {};
  Set<int> _suggestedIds = const {};

  /// From the model, by merchantKey.
  Map<String, Suggestion> _suggestions = const {};
  CategorySuggester? _suggester;
  Future<void>? _suggesting;
  bool _suggestAgain = false;
  bool _disposed = false;

  /// Null until the database has answered.
  List<SavedTransaction>? transactions;

  /// Sorted by name, including hidden ones.
  List<Account> accounts = const [];

  /// Keys and names to filter by: the accounts that aren't hidden and have transactions, then cash.
  List<(String, String)> accountFilters = const [];

  /// A key from [accountFilters], or null for everything.
  String? accountFilter;

  String? get accountFilterLabel =>
      accountFilters.where((option) => option.$1 == accountFilter).firstOrNull?.$2;

  /// The transactions that match [accountFilter].
  List<SavedTransaction> filteredTransactions = const [];

  SuggesterState suggesterState = SuggesterState.loading;
  SuggestionAccuracy? suggestionAccuracy;

  /// The ones without a suggestion first, then the most frequent merchants.
  List<UnsortedGroup> toSort = const [];

  Account? accountOf(SavedTransaction transaction) {
    final key = _accountKeys[transaction.id];
    return key == null ? null : accounts.where((account) => account.key == key).firstOrNull;
  }

  List<SavedTransaction> transactionsOf(String accountKey) => [
    for (final t in transactions ?? const <SavedTransaction>[])
      if (_accountKeys[t.id] == accountKey) t,
  ];

  void filterByAccount(String? key) {
    accountFilter = key;
    _filter();
    notifyListeners();
  }

  void _filter() {
    final transactions = this.transactions ?? const <SavedTransaction>[];
    filteredTransactions = switch (accountFilter) {
      null => transactions,
      cashFilter => [
        for (final t in transactions)
          if (t.isCashEntry) t,
      ],
      final key => transactionsOf(key),
    };
  }

  void _updateAccounts() {
    final transactions = this.transactions;
    if (transactions == null) return;
    final found = findAccounts(
      accountEvents(transactions, _duplicateRows, _balanceRows),
      _accountChoices,
    );
    accounts = found.accounts;
    _accountKeys = found.keyOfTransaction;
    final used = {for (final t in transactions) ?_accountKeys[t.id]};
    accountFilters = [
      for (final account in accounts)
        if (!account.isHidden && used.contains(account.key)) (account.key, account.label),
      if (transactions.any((t) => t.isCashEntry)) (cashFilter, 'Cash'),
    ];
    // The bar that could change the filter goes away with the second choice.
    if (accountFilters.length < 2 || !accountFilters.any((option) => option.$1 == accountFilter)) {
      accountFilter = null;
    }
    _filter();
  }

  Category? categoryOf(SavedTransaction transaction) => _categories[transaction.id];

  /// The category is the model's guess, which the owner hasn't confirmed.
  bool isSuggested(SavedTransaction transaction) => _suggestedIds.contains(transaction.id);

  /// The model's best guesses for a payment without a certain category.
  List<Category> guessesFor(SavedTransaction transaction) =>
      _suggestions[merchantKey(transaction.merchant)]?.guesses ?? const [];

  /// The categories that the owner spends in most often, to offer when the model has no guess.
  List<Category> get usualCategories {
    final counts = <Category, int>{};
    for (final category in _categories.values) {
      counts.update(category, (count) => count + 1, ifAbsent: () => 1);
    }
    final used = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return {...used, Category.food, Category.shopping, Category.groceries}.toList();
  }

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

  void _update() {
    _categorise();
    unawaited(_updateSuggestions());
  }

  /// Runs once at a time, and again if something changed meanwhile.
  Future<void> _updateSuggestions() {
    _suggestAgain = true;
    if (suggesterState == SuggesterState.unavailable) return Future.value();
    return _suggesting ??= _suggestUntilDone();
  }

  Future<void> _suggestUntilDone() async {
    try {
      while (_suggestAgain && !_disposed) {
        _suggestAgain = false;
        await _suggest();
      }
    } on Object {
      // Without the model, the app asks instead.
      suggesterState = SuggesterState.unavailable;
      _suggestions = const {};
      if (!_disposed) _categorise();
    } finally {
      // At once, so that no change slips in between the last check and this.
      _suggesting = null;
    }
  }

  Future<void> _suggest() async {
    final transactions = this.transactions;
    final merchantChoices = _merchantChoices;
    if (transactions == null || merchantChoices == null) return;
    final suggester = _suggester ??= await _loadSuggester();

    // The model needs the name as it was written, because a key has no spaces.
    final choices = <String, Category>{};
    final unsorted = <String, String>{};
    final chosenKeys = <String>{};
    final unsortedKeys = {for (final group in toSort) group.merchantKey};
    for (final t in transactions) {
      final key = merchantKey(t.merchant);
      if (key == null) continue;
      final merchantChoice = merchantChoices[key];
      // "Only this one" on an SMS says that the merchant is usually something else.
      final choice = merchantChoice ?? (t.isCashEntry ? t.ownCategory : null);
      if (choice != null) {
        if (chosenKeys.add(key)) choices[t.merchant!] = choice;
      } else if (unsortedKeys.contains(key)) {
        unsorted.putIfAbsent(t.merchant!, () => key);
      }
    }
    final result = await suggester.suggest(choices, unsorted.keys);
    if (_disposed) return;
    suggesterState = SuggesterState.ready;
    suggestionAccuracy = result.accuracy;
    _suggestions = {
      for (final MapEntry(key: name, value: suggestion) in result.suggestions.entries)
        unsorted[name]!: suggestion,
    };
    _categorise();
  }

  void _categorise() {
    final transactions = this.transactions;
    final choices = _merchantChoices;
    if (transactions == null || choices == null) return;
    final inputs = [
      for (final t in transactions)
        (
          id: t.id,
          direction: t.direction,
          kind: t.kind,
          isSelfTransfer: t.isSelfTransfer,
          relatedTo: t.relatedTo,
          merchant: t.merchant,
          ownCategory: t.ownCategory,
          wordingCategory: t.wordingCategory,
        ),
    ];
    final certain = chooseCategories(inputs, choices);
    _categories = chooseCategories(
      inputs,
      choices,
      suggestions: {
        for (final MapEntry(:key, value: suggestion) in _suggestions.entries) key: ?suggestion.sure,
      },
    );
    _suggestedIds = _categories.keys.toSet().difference(certain.keys.toSet());

    final groups = <Object, UnsortedGroup>{};
    for (final t in transactions) {
      if (!t.needsCategory || certain.containsKey(t.id)) continue;
      final key = merchantKey(t.merchant);
      groups
          .putIfAbsent(key ?? t.id, () => UnsortedGroup(key, [], _suggestions[key]))
          .transactions
          .add(t);
    }
    // Groups start in list order, so equal sizes stay newest first.
    final sorted = groups.values.indexed.toList()
      ..sort((a, b) {
        if ((a.$2.suggested == null) != (b.$2.suggested == null)) {
          return a.$2.suggested == null ? -1 : 1;
        }
        final byCount = b.$2.transactions.length.compareTo(a.$2.transactions.length);
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    toSort = [for (final (_, group) in sorted) group];
    notifyListeners();
  }

  /// True until the first import of this session ends.
  bool isFirstImport = true;
  bool importFailed = false;

  /// Android returns no messages, although the permission is granted.
  bool isInboxHidden = false;

  /// The kind of error, without its text, which could quote a message.
  String? importError;

  /// Completes when the transactions and their categories include everything in the inbox. The
  /// streams would only say so at some later moment.
  Future<void> catchUp() async {
    await refresh();
    transactions = await _database.currentTransactions();
    _merchantChoices = await _database.currentMerchantCategories();
    if (_disposed) return;
    _updateAccounts();
    _categorise();
    await _updateSuggestions();
  }

  Future<void> openAppSettings() => _reader.openAppSettings();

  Future<void> refresh() async {
    try {
      await _importer.import();
      importFailed = false;
      isInboxHidden = false;
      importError = null;
    } on Object catch (error) {
      // Also an Error, which would otherwise look as if there were no new messages.
      importFailed = true;
      isInboxHidden = error is InboxHidden;
      importError = error is PlatformException ? error.code : '${error.runtimeType}';
    }
    if (_disposed) return;
    isFirstImport = false;
    notifyListeners();
  }

  /// Android tells us about a message before the SMS app has saved it, so wait for the inbox copy.
  Future<void> _importIncoming(SmsMessage sms) async {
    if (!isLikelyTransactionSms(sms.sender, sms.body) &&
        parseBalance(sender: sms.sender, body: sms.body) == null) {
      return;
    }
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
    unawaited(_duplicates.cancel());
    unawaited(_balances.cancel());
    unawaited(_accountSettings.cancel());
    super.dispose();
  }
}

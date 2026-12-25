// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions with TableInfo<$TransactionsTable, SavedTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Direction, String> direction =
      GeneratedColumn<String>(
        'direction',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Direction>($TransactionsTable.$converterdirection);
  @override
  late final GeneratedColumnWithTypeConverter<TransactionKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TransactionKind>($TransactionsTable.$converterkind);
  static const VerificationMeta _merchantMeta = const VerificationMeta('merchant');
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta('account');
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta('reference');
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta('needsReview');
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("needs_review" IN (0, 1))'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TransactionSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TransactionSource>($TransactionsTable.$convertersource);
  static const VerificationMeta _smsIdMeta = const VerificationMeta('smsId');
  @override
  late final GeneratedColumn<String> smsId = GeneratedColumn<String>(
    'sms_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateMeta = const VerificationMeta('template');
  @override
  late final GeneratedColumn<String> template = GeneratedColumn<String>(
    'template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountType?, String> accountType =
      GeneratedColumn<String>(
        'account_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AccountType?>($TransactionsTable.$converteraccountTypen);
  static const VerificationMeta _linkedCardMeta = const VerificationMeta('linkedCard');
  @override
  late final GeneratedColumn<String> linkedCard = GeneratedColumn<String>(
    'linked_card',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta('balanceMinor');
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Category?, String> ownCategory =
      GeneratedColumn<String>(
        'own_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Category?>($TransactionsTable.$converterownCategoryn);
  @override
  late final GeneratedColumnWithTypeConverter<Category?, String> wordingCategory =
      GeneratedColumn<String>(
        'wording_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Category?>($TransactionsTable.$converterwordingCategoryn);
  static const VerificationMeta _ownDuplicateOfMeta = const VerificationMeta('ownDuplicateOf');
  @override
  late final GeneratedColumn<int> ownDuplicateOf = GeneratedColumn<int>(
    'own_duplicate_of',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _duplicateOfMeta = const VerificationMeta('duplicateOf');
  @override
  late final GeneratedColumn<int> duplicateOf = GeneratedColumn<int>(
    'duplicate_of',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relatedToMeta = const VerificationMeta('relatedTo');
  @override
  late final GeneratedColumn<int> relatedTo = GeneratedColumn<int>(
    'related_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSelfTransferMeta = const VerificationMeta('isSelfTransfer');
  @override
  late final GeneratedColumn<bool> isSelfTransfer = GeneratedColumn<bool>(
    'is_self_transfer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_self_transfer" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountMinor,
    currency,
    direction,
    kind,
    merchant,
    account,
    reference,
    occurredAt,
    needsReview,
    source,
    smsId,
    sender,
    receivedAt,
    template,
    bank,
    accountType,
    linkedCard,
    balanceMinor,
    ownCategory,
    wordingCategory,
    ownDuplicateOf,
    duplicateOf,
    relatedTo,
    isSelfTransfer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(data['amount_minor']!, _amountMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    }
    if (data.containsKey('account')) {
      context.handle(_accountMeta, account.isAcceptableOrUnknown(data['account']!, _accountMeta));
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(data['needs_review']!, _needsReviewMeta),
      );
    } else if (isInserting) {
      context.missing(_needsReviewMeta);
    }
    if (data.containsKey('sms_id')) {
      context.handle(_smsIdMeta, smsId.isAcceptableOrUnknown(data['sms_id']!, _smsIdMeta));
    }
    if (data.containsKey('sender')) {
      context.handle(_senderMeta, sender.isAcceptableOrUnknown(data['sender']!, _senderMeta));
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    }
    if (data.containsKey('bank')) {
      context.handle(_bankMeta, bank.isAcceptableOrUnknown(data['bank']!, _bankMeta));
    }
    if (data.containsKey('linked_card')) {
      context.handle(
        _linkedCardMeta,
        linkedCard.isAcceptableOrUnknown(data['linked_card']!, _linkedCardMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(data['balance_minor']!, _balanceMinorMeta),
      );
    }
    if (data.containsKey('own_duplicate_of')) {
      context.handle(
        _ownDuplicateOfMeta,
        ownDuplicateOf.isAcceptableOrUnknown(data['own_duplicate_of']!, _ownDuplicateOfMeta),
      );
    }
    if (data.containsKey('duplicate_of')) {
      context.handle(
        _duplicateOfMeta,
        duplicateOf.isAcceptableOrUnknown(data['duplicate_of']!, _duplicateOfMeta),
      );
    }
    if (data.containsKey('related_to')) {
      context.handle(
        _relatedToMeta,
        relatedTo.isAcceptableOrUnknown(data['related_to']!, _relatedToMeta),
      );
    }
    if (data.containsKey('is_self_transfer')) {
      context.handle(
        _isSelfTransferMeta,
        isSelfTransfer.isAcceptableOrUnknown(data['is_self_transfer']!, _isSelfTransferMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {smsId, receivedAt},
  ];
  @override
  SavedTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedTransaction(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      direction: $TransactionsTable.$converterdirection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}direction'],
        )!,
      ),
      kind: $TransactionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      ),
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
      source: $TransactionsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
      smsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_id'],
      ),
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      ),
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template'],
      ),
      bank: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}bank']),
      accountType: $TransactionsTable.$converteraccountTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}account_type'],
        ),
      ),
      linkedCard: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_card'],
      ),
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      ),
      ownCategory: $TransactionsTable.$converterownCategoryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}own_category'],
        ),
      ),
      wordingCategory: $TransactionsTable.$converterwordingCategoryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}wording_category'],
        ),
      ),
      ownDuplicateOf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}own_duplicate_of'],
      ),
      duplicateOf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duplicate_of'],
      ),
      relatedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}related_to'],
      ),
      isSelfTransfer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_self_transfer'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Direction, String, String> $converterdirection =
      const EnumNameConverter<Direction>(Direction.values);
  static JsonTypeConverter2<TransactionKind, String, String> $converterkind =
      const EnumNameConverter<TransactionKind>(TransactionKind.values);
  static JsonTypeConverter2<TransactionSource, String, String> $convertersource =
      const EnumNameConverter<TransactionSource>(TransactionSource.values);
  static JsonTypeConverter2<AccountType, String, String> $converteraccountType =
      const EnumNameConverter<AccountType>(AccountType.values);
  static JsonTypeConverter2<AccountType?, String?, String?> $converteraccountTypen =
      JsonTypeConverter2.asNullable($converteraccountType);
  static JsonTypeConverter2<Category, String, String> $converterownCategory =
      const EnumNameConverter<Category>(Category.values);
  static JsonTypeConverter2<Category?, String?, String?> $converterownCategoryn =
      JsonTypeConverter2.asNullable($converterownCategory);
  static JsonTypeConverter2<Category, String, String> $converterwordingCategory =
      const EnumNameConverter<Category>(Category.values);
  static JsonTypeConverter2<Category?, String?, String?> $converterwordingCategoryn =
      JsonTypeConverter2.asNullable($converterwordingCategory);
}

class SavedTransaction extends DataClass implements Insertable<SavedTransaction> {
  final int id;

  /// Paise for INR, hundredths of the unit for other currencies.
  final int amountMinor;
  final String currency;
  final Direction direction;
  final TransactionKind kind;
  final String? merchant;
  final String? account;
  final String? reference;
  final DateTime occurredAt;
  final bool needsReview;
  final TransactionSource source;

  /// Row in the phone's inbox. Android can reuse an id after a message is deleted, so it only
  /// identifies a message together with [receivedAt].
  final String? smsId;
  final String? sender;
  final DateTime receivedAt;
  final String? template;
  final String? bank;
  final AccountType? accountType;
  final String? linkedCard;
  final int? balanceMinor;

  /// What the owner chose for this transaction only.
  final Category? ownCategory;

  /// From categoryFromWording, saved because the message text isn't.
  final Category? wordingCategory;

  /// The owner's decision about duplicates: the id of the transaction that this one repeats, or its
  /// own id when it repeats nothing. Null leaves it to matchTransactions.
  final int? ownDuplicateOf;
  final int? duplicateOf;
  final int? relatedTo;
  final bool isSelfTransfer;
  const SavedTransaction({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.kind,
    this.merchant,
    this.account,
    this.reference,
    required this.occurredAt,
    required this.needsReview,
    required this.source,
    this.smsId,
    this.sender,
    required this.receivedAt,
    this.template,
    this.bank,
    this.accountType,
    this.linkedCard,
    this.balanceMinor,
    this.ownCategory,
    this.wordingCategory,
    this.ownDuplicateOf,
    this.duplicateOf,
    this.relatedTo,
    required this.isSelfTransfer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    {
      map['direction'] = Variable<String>($TransactionsTable.$converterdirection.toSql(direction));
    }
    {
      map['kind'] = Variable<String>($TransactionsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || merchant != null) {
      map['merchant'] = Variable<String>(merchant);
    }
    if (!nullToAbsent || account != null) {
      map['account'] = Variable<String>(account);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['needs_review'] = Variable<bool>(needsReview);
    {
      map['source'] = Variable<String>($TransactionsTable.$convertersource.toSql(source));
    }
    if (!nullToAbsent || smsId != null) {
      map['sms_id'] = Variable<String>(smsId);
    }
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || template != null) {
      map['template'] = Variable<String>(template);
    }
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    if (!nullToAbsent || accountType != null) {
      map['account_type'] = Variable<String>(
        $TransactionsTable.$converteraccountTypen.toSql(accountType),
      );
    }
    if (!nullToAbsent || linkedCard != null) {
      map['linked_card'] = Variable<String>(linkedCard);
    }
    if (!nullToAbsent || balanceMinor != null) {
      map['balance_minor'] = Variable<int>(balanceMinor);
    }
    if (!nullToAbsent || ownCategory != null) {
      map['own_category'] = Variable<String>(
        $TransactionsTable.$converterownCategoryn.toSql(ownCategory),
      );
    }
    if (!nullToAbsent || wordingCategory != null) {
      map['wording_category'] = Variable<String>(
        $TransactionsTable.$converterwordingCategoryn.toSql(wordingCategory),
      );
    }
    if (!nullToAbsent || ownDuplicateOf != null) {
      map['own_duplicate_of'] = Variable<int>(ownDuplicateOf);
    }
    if (!nullToAbsent || duplicateOf != null) {
      map['duplicate_of'] = Variable<int>(duplicateOf);
    }
    if (!nullToAbsent || relatedTo != null) {
      map['related_to'] = Variable<int>(relatedTo);
    }
    map['is_self_transfer'] = Variable<bool>(isSelfTransfer);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      direction: Value(direction),
      kind: Value(kind),
      merchant: merchant == null && nullToAbsent ? const Value.absent() : Value(merchant),
      account: account == null && nullToAbsent ? const Value.absent() : Value(account),
      reference: reference == null && nullToAbsent ? const Value.absent() : Value(reference),
      occurredAt: Value(occurredAt),
      needsReview: Value(needsReview),
      source: Value(source),
      smsId: smsId == null && nullToAbsent ? const Value.absent() : Value(smsId),
      sender: sender == null && nullToAbsent ? const Value.absent() : Value(sender),
      receivedAt: Value(receivedAt),
      template: template == null && nullToAbsent ? const Value.absent() : Value(template),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      accountType: accountType == null && nullToAbsent ? const Value.absent() : Value(accountType),
      linkedCard: linkedCard == null && nullToAbsent ? const Value.absent() : Value(linkedCard),
      balanceMinor: balanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceMinor),
      ownCategory: ownCategory == null && nullToAbsent ? const Value.absent() : Value(ownCategory),
      wordingCategory: wordingCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(wordingCategory),
      ownDuplicateOf: ownDuplicateOf == null && nullToAbsent
          ? const Value.absent()
          : Value(ownDuplicateOf),
      duplicateOf: duplicateOf == null && nullToAbsent ? const Value.absent() : Value(duplicateOf),
      relatedTo: relatedTo == null && nullToAbsent ? const Value.absent() : Value(relatedTo),
      isSelfTransfer: Value(isSelfTransfer),
    );
  }

  factory SavedTransaction.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedTransaction(
      id: serializer.fromJson<int>(json['id']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      direction: $TransactionsTable.$converterdirection.fromJson(
        serializer.fromJson<String>(json['direction']),
      ),
      kind: $TransactionsTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      merchant: serializer.fromJson<String?>(json['merchant']),
      account: serializer.fromJson<String?>(json['account']),
      reference: serializer.fromJson<String?>(json['reference']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
      source: $TransactionsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      smsId: serializer.fromJson<String?>(json['smsId']),
      sender: serializer.fromJson<String?>(json['sender']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      template: serializer.fromJson<String?>(json['template']),
      bank: serializer.fromJson<String?>(json['bank']),
      accountType: $TransactionsTable.$converteraccountTypen.fromJson(
        serializer.fromJson<String?>(json['accountType']),
      ),
      linkedCard: serializer.fromJson<String?>(json['linkedCard']),
      balanceMinor: serializer.fromJson<int?>(json['balanceMinor']),
      ownCategory: $TransactionsTable.$converterownCategoryn.fromJson(
        serializer.fromJson<String?>(json['ownCategory']),
      ),
      wordingCategory: $TransactionsTable.$converterwordingCategoryn.fromJson(
        serializer.fromJson<String?>(json['wordingCategory']),
      ),
      ownDuplicateOf: serializer.fromJson<int?>(json['ownDuplicateOf']),
      duplicateOf: serializer.fromJson<int?>(json['duplicateOf']),
      relatedTo: serializer.fromJson<int?>(json['relatedTo']),
      isSelfTransfer: serializer.fromJson<bool>(json['isSelfTransfer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'direction': serializer.toJson<String>(
        $TransactionsTable.$converterdirection.toJson(direction),
      ),
      'kind': serializer.toJson<String>($TransactionsTable.$converterkind.toJson(kind)),
      'merchant': serializer.toJson<String?>(merchant),
      'account': serializer.toJson<String?>(account),
      'reference': serializer.toJson<String?>(reference),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'needsReview': serializer.toJson<bool>(needsReview),
      'source': serializer.toJson<String>($TransactionsTable.$convertersource.toJson(source)),
      'smsId': serializer.toJson<String?>(smsId),
      'sender': serializer.toJson<String?>(sender),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'template': serializer.toJson<String?>(template),
      'bank': serializer.toJson<String?>(bank),
      'accountType': serializer.toJson<String?>(
        $TransactionsTable.$converteraccountTypen.toJson(accountType),
      ),
      'linkedCard': serializer.toJson<String?>(linkedCard),
      'balanceMinor': serializer.toJson<int?>(balanceMinor),
      'ownCategory': serializer.toJson<String?>(
        $TransactionsTable.$converterownCategoryn.toJson(ownCategory),
      ),
      'wordingCategory': serializer.toJson<String?>(
        $TransactionsTable.$converterwordingCategoryn.toJson(wordingCategory),
      ),
      'ownDuplicateOf': serializer.toJson<int?>(ownDuplicateOf),
      'duplicateOf': serializer.toJson<int?>(duplicateOf),
      'relatedTo': serializer.toJson<int?>(relatedTo),
      'isSelfTransfer': serializer.toJson<bool>(isSelfTransfer),
    };
  }

  SavedTransaction copyWith({
    int? id,
    int? amountMinor,
    String? currency,
    Direction? direction,
    TransactionKind? kind,
    Value<String?> merchant = const Value.absent(),
    Value<String?> account = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    DateTime? occurredAt,
    bool? needsReview,
    TransactionSource? source,
    Value<String?> smsId = const Value.absent(),
    Value<String?> sender = const Value.absent(),
    DateTime? receivedAt,
    Value<String?> template = const Value.absent(),
    Value<String?> bank = const Value.absent(),
    Value<AccountType?> accountType = const Value.absent(),
    Value<String?> linkedCard = const Value.absent(),
    Value<int?> balanceMinor = const Value.absent(),
    Value<Category?> ownCategory = const Value.absent(),
    Value<Category?> wordingCategory = const Value.absent(),
    Value<int?> ownDuplicateOf = const Value.absent(),
    Value<int?> duplicateOf = const Value.absent(),
    Value<int?> relatedTo = const Value.absent(),
    bool? isSelfTransfer,
  }) => SavedTransaction(
    id: id ?? this.id,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    direction: direction ?? this.direction,
    kind: kind ?? this.kind,
    merchant: merchant.present ? merchant.value : this.merchant,
    account: account.present ? account.value : this.account,
    reference: reference.present ? reference.value : this.reference,
    occurredAt: occurredAt ?? this.occurredAt,
    needsReview: needsReview ?? this.needsReview,
    source: source ?? this.source,
    smsId: smsId.present ? smsId.value : this.smsId,
    sender: sender.present ? sender.value : this.sender,
    receivedAt: receivedAt ?? this.receivedAt,
    template: template.present ? template.value : this.template,
    bank: bank.present ? bank.value : this.bank,
    accountType: accountType.present ? accountType.value : this.accountType,
    linkedCard: linkedCard.present ? linkedCard.value : this.linkedCard,
    balanceMinor: balanceMinor.present ? balanceMinor.value : this.balanceMinor,
    ownCategory: ownCategory.present ? ownCategory.value : this.ownCategory,
    wordingCategory: wordingCategory.present ? wordingCategory.value : this.wordingCategory,
    ownDuplicateOf: ownDuplicateOf.present ? ownDuplicateOf.value : this.ownDuplicateOf,
    duplicateOf: duplicateOf.present ? duplicateOf.value : this.duplicateOf,
    relatedTo: relatedTo.present ? relatedTo.value : this.relatedTo,
    isSelfTransfer: isSelfTransfer ?? this.isSelfTransfer,
  );
  SavedTransaction copyWithCompanion(TransactionsCompanion data) {
    return SavedTransaction(
      id: data.id.present ? data.id.value : this.id,
      amountMinor: data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      direction: data.direction.present ? data.direction.value : this.direction,
      kind: data.kind.present ? data.kind.value : this.kind,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      account: data.account.present ? data.account.value : this.account,
      reference: data.reference.present ? data.reference.value : this.reference,
      occurredAt: data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      needsReview: data.needsReview.present ? data.needsReview.value : this.needsReview,
      source: data.source.present ? data.source.value : this.source,
      smsId: data.smsId.present ? data.smsId.value : this.smsId,
      sender: data.sender.present ? data.sender.value : this.sender,
      receivedAt: data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
      template: data.template.present ? data.template.value : this.template,
      bank: data.bank.present ? data.bank.value : this.bank,
      accountType: data.accountType.present ? data.accountType.value : this.accountType,
      linkedCard: data.linkedCard.present ? data.linkedCard.value : this.linkedCard,
      balanceMinor: data.balanceMinor.present ? data.balanceMinor.value : this.balanceMinor,
      ownCategory: data.ownCategory.present ? data.ownCategory.value : this.ownCategory,
      wordingCategory: data.wordingCategory.present
          ? data.wordingCategory.value
          : this.wordingCategory,
      ownDuplicateOf: data.ownDuplicateOf.present ? data.ownDuplicateOf.value : this.ownDuplicateOf,
      duplicateOf: data.duplicateOf.present ? data.duplicateOf.value : this.duplicateOf,
      relatedTo: data.relatedTo.present ? data.relatedTo.value : this.relatedTo,
      isSelfTransfer: data.isSelfTransfer.present ? data.isSelfTransfer.value : this.isSelfTransfer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedTransaction(')
          ..write('id: $id, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('direction: $direction, ')
          ..write('kind: $kind, ')
          ..write('merchant: $merchant, ')
          ..write('account: $account, ')
          ..write('reference: $reference, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('needsReview: $needsReview, ')
          ..write('source: $source, ')
          ..write('smsId: $smsId, ')
          ..write('sender: $sender, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('template: $template, ')
          ..write('bank: $bank, ')
          ..write('accountType: $accountType, ')
          ..write('linkedCard: $linkedCard, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('ownCategory: $ownCategory, ')
          ..write('wordingCategory: $wordingCategory, ')
          ..write('ownDuplicateOf: $ownDuplicateOf, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('relatedTo: $relatedTo, ')
          ..write('isSelfTransfer: $isSelfTransfer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    amountMinor,
    currency,
    direction,
    kind,
    merchant,
    account,
    reference,
    occurredAt,
    needsReview,
    source,
    smsId,
    sender,
    receivedAt,
    template,
    bank,
    accountType,
    linkedCard,
    balanceMinor,
    ownCategory,
    wordingCategory,
    ownDuplicateOf,
    duplicateOf,
    relatedTo,
    isSelfTransfer,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedTransaction &&
          other.id == this.id &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.direction == this.direction &&
          other.kind == this.kind &&
          other.merchant == this.merchant &&
          other.account == this.account &&
          other.reference == this.reference &&
          other.occurredAt == this.occurredAt &&
          other.needsReview == this.needsReview &&
          other.source == this.source &&
          other.smsId == this.smsId &&
          other.sender == this.sender &&
          other.receivedAt == this.receivedAt &&
          other.template == this.template &&
          other.bank == this.bank &&
          other.accountType == this.accountType &&
          other.linkedCard == this.linkedCard &&
          other.balanceMinor == this.balanceMinor &&
          other.ownCategory == this.ownCategory &&
          other.wordingCategory == this.wordingCategory &&
          other.ownDuplicateOf == this.ownDuplicateOf &&
          other.duplicateOf == this.duplicateOf &&
          other.relatedTo == this.relatedTo &&
          other.isSelfTransfer == this.isSelfTransfer);
}

class TransactionsCompanion extends UpdateCompanion<SavedTransaction> {
  final Value<int> id;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<Direction> direction;
  final Value<TransactionKind> kind;
  final Value<String?> merchant;
  final Value<String?> account;
  final Value<String?> reference;
  final Value<DateTime> occurredAt;
  final Value<bool> needsReview;
  final Value<TransactionSource> source;
  final Value<String?> smsId;
  final Value<String?> sender;
  final Value<DateTime> receivedAt;
  final Value<String?> template;
  final Value<String?> bank;
  final Value<AccountType?> accountType;
  final Value<String?> linkedCard;
  final Value<int?> balanceMinor;
  final Value<Category?> ownCategory;
  final Value<Category?> wordingCategory;
  final Value<int?> ownDuplicateOf;
  final Value<int?> duplicateOf;
  final Value<int?> relatedTo;
  final Value<bool> isSelfTransfer;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.direction = const Value.absent(),
    this.kind = const Value.absent(),
    this.merchant = const Value.absent(),
    this.account = const Value.absent(),
    this.reference = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.source = const Value.absent(),
    this.smsId = const Value.absent(),
    this.sender = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.template = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountType = const Value.absent(),
    this.linkedCard = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.ownCategory = const Value.absent(),
    this.wordingCategory = const Value.absent(),
    this.ownDuplicateOf = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.relatedTo = const Value.absent(),
    this.isSelfTransfer = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int amountMinor,
    required String currency,
    required Direction direction,
    required TransactionKind kind,
    this.merchant = const Value.absent(),
    this.account = const Value.absent(),
    this.reference = const Value.absent(),
    required DateTime occurredAt,
    required bool needsReview,
    required TransactionSource source,
    this.smsId = const Value.absent(),
    this.sender = const Value.absent(),
    required DateTime receivedAt,
    this.template = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountType = const Value.absent(),
    this.linkedCard = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.ownCategory = const Value.absent(),
    this.wordingCategory = const Value.absent(),
    this.ownDuplicateOf = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.relatedTo = const Value.absent(),
    this.isSelfTransfer = const Value.absent(),
  }) : amountMinor = Value(amountMinor),
       currency = Value(currency),
       direction = Value(direction),
       kind = Value(kind),
       occurredAt = Value(occurredAt),
       needsReview = Value(needsReview),
       source = Value(source),
       receivedAt = Value(receivedAt);
  static Insertable<SavedTransaction> custom({
    Expression<int>? id,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? direction,
    Expression<String>? kind,
    Expression<String>? merchant,
    Expression<String>? account,
    Expression<String>? reference,
    Expression<DateTime>? occurredAt,
    Expression<bool>? needsReview,
    Expression<String>? source,
    Expression<String>? smsId,
    Expression<String>? sender,
    Expression<DateTime>? receivedAt,
    Expression<String>? template,
    Expression<String>? bank,
    Expression<String>? accountType,
    Expression<String>? linkedCard,
    Expression<int>? balanceMinor,
    Expression<String>? ownCategory,
    Expression<String>? wordingCategory,
    Expression<int>? ownDuplicateOf,
    Expression<int>? duplicateOf,
    Expression<int>? relatedTo,
    Expression<bool>? isSelfTransfer,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (direction != null) 'direction': direction,
      if (kind != null) 'kind': kind,
      if (merchant != null) 'merchant': merchant,
      if (account != null) 'account': account,
      if (reference != null) 'reference': reference,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (needsReview != null) 'needs_review': needsReview,
      if (source != null) 'source': source,
      if (smsId != null) 'sms_id': smsId,
      if (sender != null) 'sender': sender,
      if (receivedAt != null) 'received_at': receivedAt,
      if (template != null) 'template': template,
      if (bank != null) 'bank': bank,
      if (accountType != null) 'account_type': accountType,
      if (linkedCard != null) 'linked_card': linkedCard,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (ownCategory != null) 'own_category': ownCategory,
      if (wordingCategory != null) 'wording_category': wordingCategory,
      if (ownDuplicateOf != null) 'own_duplicate_of': ownDuplicateOf,
      if (duplicateOf != null) 'duplicate_of': duplicateOf,
      if (relatedTo != null) 'related_to': relatedTo,
      if (isSelfTransfer != null) 'is_self_transfer': isSelfTransfer,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<Direction>? direction,
    Value<TransactionKind>? kind,
    Value<String?>? merchant,
    Value<String?>? account,
    Value<String?>? reference,
    Value<DateTime>? occurredAt,
    Value<bool>? needsReview,
    Value<TransactionSource>? source,
    Value<String?>? smsId,
    Value<String?>? sender,
    Value<DateTime>? receivedAt,
    Value<String?>? template,
    Value<String?>? bank,
    Value<AccountType?>? accountType,
    Value<String?>? linkedCard,
    Value<int?>? balanceMinor,
    Value<Category?>? ownCategory,
    Value<Category?>? wordingCategory,
    Value<int?>? ownDuplicateOf,
    Value<int?>? duplicateOf,
    Value<int?>? relatedTo,
    Value<bool>? isSelfTransfer,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      direction: direction ?? this.direction,
      kind: kind ?? this.kind,
      merchant: merchant ?? this.merchant,
      account: account ?? this.account,
      reference: reference ?? this.reference,
      occurredAt: occurredAt ?? this.occurredAt,
      needsReview: needsReview ?? this.needsReview,
      source: source ?? this.source,
      smsId: smsId ?? this.smsId,
      sender: sender ?? this.sender,
      receivedAt: receivedAt ?? this.receivedAt,
      template: template ?? this.template,
      bank: bank ?? this.bank,
      accountType: accountType ?? this.accountType,
      linkedCard: linkedCard ?? this.linkedCard,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      ownCategory: ownCategory ?? this.ownCategory,
      wordingCategory: wordingCategory ?? this.wordingCategory,
      ownDuplicateOf: ownDuplicateOf ?? this.ownDuplicateOf,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      relatedTo: relatedTo ?? this.relatedTo,
      isSelfTransfer: isSelfTransfer ?? this.isSelfTransfer,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(
        $TransactionsTable.$converterdirection.toSql(direction.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>($TransactionsTable.$converterkind.toSql(kind.value));
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (source.present) {
      map['source'] = Variable<String>($TransactionsTable.$convertersource.toSql(source.value));
    }
    if (smsId.present) {
      map['sms_id'] = Variable<String>(smsId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (template.present) {
      map['template'] = Variable<String>(template.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (accountType.present) {
      map['account_type'] = Variable<String>(
        $TransactionsTable.$converteraccountTypen.toSql(accountType.value),
      );
    }
    if (linkedCard.present) {
      map['linked_card'] = Variable<String>(linkedCard.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (ownCategory.present) {
      map['own_category'] = Variable<String>(
        $TransactionsTable.$converterownCategoryn.toSql(ownCategory.value),
      );
    }
    if (wordingCategory.present) {
      map['wording_category'] = Variable<String>(
        $TransactionsTable.$converterwordingCategoryn.toSql(wordingCategory.value),
      );
    }
    if (ownDuplicateOf.present) {
      map['own_duplicate_of'] = Variable<int>(ownDuplicateOf.value);
    }
    if (duplicateOf.present) {
      map['duplicate_of'] = Variable<int>(duplicateOf.value);
    }
    if (relatedTo.present) {
      map['related_to'] = Variable<int>(relatedTo.value);
    }
    if (isSelfTransfer.present) {
      map['is_self_transfer'] = Variable<bool>(isSelfTransfer.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('direction: $direction, ')
          ..write('kind: $kind, ')
          ..write('merchant: $merchant, ')
          ..write('account: $account, ')
          ..write('reference: $reference, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('needsReview: $needsReview, ')
          ..write('source: $source, ')
          ..write('smsId: $smsId, ')
          ..write('sender: $sender, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('template: $template, ')
          ..write('bank: $bank, ')
          ..write('accountType: $accountType, ')
          ..write('linkedCard: $linkedCard, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('ownCategory: $ownCategory, ')
          ..write('wordingCategory: $wordingCategory, ')
          ..write('ownDuplicateOf: $ownDuplicateOf, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('relatedTo: $relatedTo, ')
          ..write('isSelfTransfer: $isSelfTransfer')
          ..write(')'))
        .toString();
  }
}

class $MerchantCategoriesTable extends MerchantCategories
    with TableInfo<$MerchantCategoriesTable, MerchantCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _merchantMeta = const VerificationMeta('merchant');
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Category, String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Category>($MerchantCategoriesTable.$convertercategory);
  @override
  List<GeneratedColumn> get $columns => [merchant, category];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    } else if (isInserting) {
      context.missing(_merchantMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {merchant};
  @override
  MerchantCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantCategory(
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      )!,
      category: $MerchantCategoriesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      ),
    );
  }

  @override
  $MerchantCategoriesTable createAlias(String alias) {
    return $MerchantCategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Category, String, String> $convertercategory =
      const EnumNameConverter<Category>(Category.values);
}

class MerchantCategory extends DataClass implements Insertable<MerchantCategory> {
  /// From merchantKey.
  final String merchant;
  final Category category;
  const MerchantCategory({required this.merchant, required this.category});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['merchant'] = Variable<String>(merchant);
    {
      map['category'] = Variable<String>(
        $MerchantCategoriesTable.$convertercategory.toSql(category),
      );
    }
    return map;
  }

  MerchantCategoriesCompanion toCompanion(bool nullToAbsent) {
    return MerchantCategoriesCompanion(merchant: Value(merchant), category: Value(category));
  }

  factory MerchantCategory.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantCategory(
      merchant: serializer.fromJson<String>(json['merchant']),
      category: $MerchantCategoriesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'merchant': serializer.toJson<String>(merchant),
      'category': serializer.toJson<String>(
        $MerchantCategoriesTable.$convertercategory.toJson(category),
      ),
    };
  }

  MerchantCategory copyWith({String? merchant, Category? category}) =>
      MerchantCategory(merchant: merchant ?? this.merchant, category: category ?? this.category);
  MerchantCategory copyWithCompanion(MerchantCategoriesCompanion data) {
    return MerchantCategory(
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategory(')
          ..write('merchant: $merchant, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(merchant, category);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantCategory &&
          other.merchant == this.merchant &&
          other.category == this.category);
}

class MerchantCategoriesCompanion extends UpdateCompanion<MerchantCategory> {
  final Value<String> merchant;
  final Value<Category> category;
  final Value<int> rowid;
  const MerchantCategoriesCompanion({
    this.merchant = const Value.absent(),
    this.category = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantCategoriesCompanion.insert({
    required String merchant,
    required Category category,
    this.rowid = const Value.absent(),
  }) : merchant = Value(merchant),
       category = Value(category);
  static Insertable<MerchantCategory> custom({
    Expression<String>? merchant,
    Expression<String>? category,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (merchant != null) 'merchant': merchant,
      if (category != null) 'category': category,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantCategoriesCompanion copyWith({
    Value<String>? merchant,
    Value<Category>? category,
    Value<int>? rowid,
  }) {
    return MerchantCategoriesCompanion(
      merchant: merchant ?? this.merchant,
      category: category ?? this.category,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $MerchantCategoriesTable.$convertercategory.toSql(category.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategoriesCompanion(')
          ..write('merchant: $merchant, ')
          ..write('category: $category, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BalanceReportsTable extends BalanceReports
    with TableInfo<$BalanceReportsTable, BalanceReport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BalanceReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _smsIdMeta = const VerificationMeta('smsId');
  @override
  late final GeneratedColumn<String> smsId = GeneratedColumn<String>(
    'sms_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta('account');
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountType?, String> accountType =
      GeneratedColumn<String>(
        'account_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AccountType?>($BalanceReportsTable.$converteraccountTypen);
  static const VerificationMeta _linkedCardMeta = const VerificationMeta('linkedCard');
  @override
  late final GeneratedColumn<String> linkedCard = GeneratedColumn<String>(
    'linked_card',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta('balanceMinor');
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    smsId,
    receivedAt,
    bank,
    account,
    accountType,
    linkedCard,
    balanceMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balance_reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<BalanceReport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sms_id')) {
      context.handle(_smsIdMeta, smsId.isAcceptableOrUnknown(data['sms_id']!, _smsIdMeta));
    } else if (isInserting) {
      context.missing(_smsIdMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(_bankMeta, bank.isAcceptableOrUnknown(data['bank']!, _bankMeta));
    }
    if (data.containsKey('account')) {
      context.handle(_accountMeta, account.isAcceptableOrUnknown(data['account']!, _accountMeta));
    }
    if (data.containsKey('linked_card')) {
      context.handle(
        _linkedCardMeta,
        linkedCard.isAcceptableOrUnknown(data['linked_card']!, _linkedCardMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(data['balance_minor']!, _balanceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_balanceMinorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {smsId, receivedAt};
  @override
  BalanceReport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceReport(
      smsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_id'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      bank: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}bank']),
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      ),
      accountType: $BalanceReportsTable.$converteraccountTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}account_type'],
        ),
      ),
      linkedCard: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_card'],
      ),
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      )!,
    );
  }

  @override
  $BalanceReportsTable createAlias(String alias) {
    return $BalanceReportsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountType, String, String> $converteraccountType =
      const EnumNameConverter<AccountType>(AccountType.values);
  static JsonTypeConverter2<AccountType?, String?, String?> $converteraccountTypen =
      JsonTypeConverter2.asNullable($converteraccountType);
}

class BalanceReport extends DataClass implements Insertable<BalanceReport> {
  final String smsId;
  final DateTime receivedAt;
  final String? bank;
  final String? account;
  final AccountType? accountType;
  final String? linkedCard;
  final int balanceMinor;
  const BalanceReport({
    required this.smsId,
    required this.receivedAt,
    this.bank,
    this.account,
    this.accountType,
    this.linkedCard,
    required this.balanceMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sms_id'] = Variable<String>(smsId);
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    if (!nullToAbsent || account != null) {
      map['account'] = Variable<String>(account);
    }
    if (!nullToAbsent || accountType != null) {
      map['account_type'] = Variable<String>(
        $BalanceReportsTable.$converteraccountTypen.toSql(accountType),
      );
    }
    if (!nullToAbsent || linkedCard != null) {
      map['linked_card'] = Variable<String>(linkedCard);
    }
    map['balance_minor'] = Variable<int>(balanceMinor);
    return map;
  }

  BalanceReportsCompanion toCompanion(bool nullToAbsent) {
    return BalanceReportsCompanion(
      smsId: Value(smsId),
      receivedAt: Value(receivedAt),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      account: account == null && nullToAbsent ? const Value.absent() : Value(account),
      accountType: accountType == null && nullToAbsent ? const Value.absent() : Value(accountType),
      linkedCard: linkedCard == null && nullToAbsent ? const Value.absent() : Value(linkedCard),
      balanceMinor: Value(balanceMinor),
    );
  }

  factory BalanceReport.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceReport(
      smsId: serializer.fromJson<String>(json['smsId']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      bank: serializer.fromJson<String?>(json['bank']),
      account: serializer.fromJson<String?>(json['account']),
      accountType: $BalanceReportsTable.$converteraccountTypen.fromJson(
        serializer.fromJson<String?>(json['accountType']),
      ),
      linkedCard: serializer.fromJson<String?>(json['linkedCard']),
      balanceMinor: serializer.fromJson<int>(json['balanceMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'smsId': serializer.toJson<String>(smsId),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'bank': serializer.toJson<String?>(bank),
      'account': serializer.toJson<String?>(account),
      'accountType': serializer.toJson<String?>(
        $BalanceReportsTable.$converteraccountTypen.toJson(accountType),
      ),
      'linkedCard': serializer.toJson<String?>(linkedCard),
      'balanceMinor': serializer.toJson<int>(balanceMinor),
    };
  }

  BalanceReport copyWith({
    String? smsId,
    DateTime? receivedAt,
    Value<String?> bank = const Value.absent(),
    Value<String?> account = const Value.absent(),
    Value<AccountType?> accountType = const Value.absent(),
    Value<String?> linkedCard = const Value.absent(),
    int? balanceMinor,
  }) => BalanceReport(
    smsId: smsId ?? this.smsId,
    receivedAt: receivedAt ?? this.receivedAt,
    bank: bank.present ? bank.value : this.bank,
    account: account.present ? account.value : this.account,
    accountType: accountType.present ? accountType.value : this.accountType,
    linkedCard: linkedCard.present ? linkedCard.value : this.linkedCard,
    balanceMinor: balanceMinor ?? this.balanceMinor,
  );
  BalanceReport copyWithCompanion(BalanceReportsCompanion data) {
    return BalanceReport(
      smsId: data.smsId.present ? data.smsId.value : this.smsId,
      receivedAt: data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
      bank: data.bank.present ? data.bank.value : this.bank,
      account: data.account.present ? data.account.value : this.account,
      accountType: data.accountType.present ? data.accountType.value : this.accountType,
      linkedCard: data.linkedCard.present ? data.linkedCard.value : this.linkedCard,
      balanceMinor: data.balanceMinor.present ? data.balanceMinor.value : this.balanceMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceReport(')
          ..write('smsId: $smsId, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('bank: $bank, ')
          ..write('account: $account, ')
          ..write('accountType: $accountType, ')
          ..write('linkedCard: $linkedCard, ')
          ..write('balanceMinor: $balanceMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(smsId, receivedAt, bank, account, accountType, linkedCard, balanceMinor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceReport &&
          other.smsId == this.smsId &&
          other.receivedAt == this.receivedAt &&
          other.bank == this.bank &&
          other.account == this.account &&
          other.accountType == this.accountType &&
          other.linkedCard == this.linkedCard &&
          other.balanceMinor == this.balanceMinor);
}

class BalanceReportsCompanion extends UpdateCompanion<BalanceReport> {
  final Value<String> smsId;
  final Value<DateTime> receivedAt;
  final Value<String?> bank;
  final Value<String?> account;
  final Value<AccountType?> accountType;
  final Value<String?> linkedCard;
  final Value<int> balanceMinor;
  final Value<int> rowid;
  const BalanceReportsCompanion({
    this.smsId = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.bank = const Value.absent(),
    this.account = const Value.absent(),
    this.accountType = const Value.absent(),
    this.linkedCard = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BalanceReportsCompanion.insert({
    required String smsId,
    required DateTime receivedAt,
    this.bank = const Value.absent(),
    this.account = const Value.absent(),
    this.accountType = const Value.absent(),
    this.linkedCard = const Value.absent(),
    required int balanceMinor,
    this.rowid = const Value.absent(),
  }) : smsId = Value(smsId),
       receivedAt = Value(receivedAt),
       balanceMinor = Value(balanceMinor);
  static Insertable<BalanceReport> custom({
    Expression<String>? smsId,
    Expression<DateTime>? receivedAt,
    Expression<String>? bank,
    Expression<String>? account,
    Expression<String>? accountType,
    Expression<String>? linkedCard,
    Expression<int>? balanceMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (smsId != null) 'sms_id': smsId,
      if (receivedAt != null) 'received_at': receivedAt,
      if (bank != null) 'bank': bank,
      if (account != null) 'account': account,
      if (accountType != null) 'account_type': accountType,
      if (linkedCard != null) 'linked_card': linkedCard,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BalanceReportsCompanion copyWith({
    Value<String>? smsId,
    Value<DateTime>? receivedAt,
    Value<String?>? bank,
    Value<String?>? account,
    Value<AccountType?>? accountType,
    Value<String?>? linkedCard,
    Value<int>? balanceMinor,
    Value<int>? rowid,
  }) {
    return BalanceReportsCompanion(
      smsId: smsId ?? this.smsId,
      receivedAt: receivedAt ?? this.receivedAt,
      bank: bank ?? this.bank,
      account: account ?? this.account,
      accountType: accountType ?? this.accountType,
      linkedCard: linkedCard ?? this.linkedCard,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (smsId.present) {
      map['sms_id'] = Variable<String>(smsId.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (accountType.present) {
      map['account_type'] = Variable<String>(
        $BalanceReportsTable.$converteraccountTypen.toSql(accountType.value),
      );
    }
    if (linkedCard.present) {
      map['linked_card'] = Variable<String>(linkedCard.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceReportsCompanion(')
          ..write('smsId: $smsId, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('bank: $bank, ')
          ..write('account: $account, ')
          ..write('accountType: $accountType, ')
          ..write('linkedCard: $linkedCard, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountSettingsTable extends AccountSettings
    with TableInfo<$AccountSettingsTable, AccountSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountKeyMeta = const VerificationMeta('accountKey');
  @override
  late final GeneratedColumn<String> accountKey = GeneratedColumn<String>(
    'account_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountType?, String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<AccountType?>($AccountSettingsTable.$convertertypen);
  static const VerificationMeta _mergedIntoMeta = const VerificationMeta('mergedInto');
  @override
  late final GeneratedColumn<String> mergedInto = GeneratedColumn<String>(
    'merged_into',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta('isHidden');
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_hidden" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creditLimitMinorMeta = const VerificationMeta('creditLimitMinor');
  @override
  late final GeneratedColumn<int> creditLimitMinor = GeneratedColumn<int>(
    'credit_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountKey,
    name,
    type,
    mergedInto,
    isHidden,
    creditLimitMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_key')) {
      context.handle(
        _accountKeyMeta,
        accountKey.isAcceptableOrUnknown(data['account_key']!, _accountKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_accountKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('merged_into')) {
      context.handle(
        _mergedIntoMeta,
        mergedInto.isAcceptableOrUnknown(data['merged_into']!, _mergedIntoMeta),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('credit_limit_minor')) {
      context.handle(
        _creditLimitMinorMeta,
        creditLimitMinor.isAcceptableOrUnknown(data['credit_limit_minor']!, _creditLimitMinorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountKey};
  @override
  AccountSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountSettingsRow(
      accountKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_key'],
      )!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name']),
      type: $AccountSettingsTable.$convertertypen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type']),
      ),
      mergedInto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merged_into'],
      ),
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      creditLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_minor'],
      ),
    );
  }

  @override
  $AccountSettingsTable createAlias(String alias) {
    return $AccountSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountType, String, String> $convertertype =
      const EnumNameConverter<AccountType>(AccountType.values);
  static JsonTypeConverter2<AccountType?, String?, String?> $convertertypen =
      JsonTypeConverter2.asNullable($convertertype);
}

class AccountSettingsRow extends DataClass implements Insertable<AccountSettingsRow> {
  /// From findAccounts.
  final String accountKey;
  final String? name;
  final AccountType? type;
  final String? mergedInto;
  final bool isHidden;
  final int? creditLimitMinor;
  const AccountSettingsRow({
    required this.accountKey,
    this.name,
    this.type,
    this.mergedInto,
    required this.isHidden,
    this.creditLimitMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_key'] = Variable<String>(accountKey);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>($AccountSettingsTable.$convertertypen.toSql(type));
    }
    if (!nullToAbsent || mergedInto != null) {
      map['merged_into'] = Variable<String>(mergedInto);
    }
    map['is_hidden'] = Variable<bool>(isHidden);
    if (!nullToAbsent || creditLimitMinor != null) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor);
    }
    return map;
  }

  AccountSettingsCompanion toCompanion(bool nullToAbsent) {
    return AccountSettingsCompanion(
      accountKey: Value(accountKey),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      mergedInto: mergedInto == null && nullToAbsent ? const Value.absent() : Value(mergedInto),
      isHidden: Value(isHidden),
      creditLimitMinor: creditLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitMinor),
    );
  }

  factory AccountSettingsRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountSettingsRow(
      accountKey: serializer.fromJson<String>(json['accountKey']),
      name: serializer.fromJson<String?>(json['name']),
      type: $AccountSettingsTable.$convertertypen.fromJson(
        serializer.fromJson<String?>(json['type']),
      ),
      mergedInto: serializer.fromJson<String?>(json['mergedInto']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      creditLimitMinor: serializer.fromJson<int?>(json['creditLimitMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountKey': serializer.toJson<String>(accountKey),
      'name': serializer.toJson<String?>(name),
      'type': serializer.toJson<String?>($AccountSettingsTable.$convertertypen.toJson(type)),
      'mergedInto': serializer.toJson<String?>(mergedInto),
      'isHidden': serializer.toJson<bool>(isHidden),
      'creditLimitMinor': serializer.toJson<int?>(creditLimitMinor),
    };
  }

  AccountSettingsRow copyWith({
    String? accountKey,
    Value<String?> name = const Value.absent(),
    Value<AccountType?> type = const Value.absent(),
    Value<String?> mergedInto = const Value.absent(),
    bool? isHidden,
    Value<int?> creditLimitMinor = const Value.absent(),
  }) => AccountSettingsRow(
    accountKey: accountKey ?? this.accountKey,
    name: name.present ? name.value : this.name,
    type: type.present ? type.value : this.type,
    mergedInto: mergedInto.present ? mergedInto.value : this.mergedInto,
    isHidden: isHidden ?? this.isHidden,
    creditLimitMinor: creditLimitMinor.present ? creditLimitMinor.value : this.creditLimitMinor,
  );
  AccountSettingsRow copyWithCompanion(AccountSettingsCompanion data) {
    return AccountSettingsRow(
      accountKey: data.accountKey.present ? data.accountKey.value : this.accountKey,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      mergedInto: data.mergedInto.present ? data.mergedInto.value : this.mergedInto,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      creditLimitMinor: data.creditLimitMinor.present
          ? data.creditLimitMinor.value
          : this.creditLimitMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountSettingsRow(')
          ..write('accountKey: $accountKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('mergedInto: $mergedInto, ')
          ..write('isHidden: $isHidden, ')
          ..write('creditLimitMinor: $creditLimitMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountKey, name, type, mergedInto, isHidden, creditLimitMinor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountSettingsRow &&
          other.accountKey == this.accountKey &&
          other.name == this.name &&
          other.type == this.type &&
          other.mergedInto == this.mergedInto &&
          other.isHidden == this.isHidden &&
          other.creditLimitMinor == this.creditLimitMinor);
}

class AccountSettingsCompanion extends UpdateCompanion<AccountSettingsRow> {
  final Value<String> accountKey;
  final Value<String?> name;
  final Value<AccountType?> type;
  final Value<String?> mergedInto;
  final Value<bool> isHidden;
  final Value<int?> creditLimitMinor;
  final Value<int> rowid;
  const AccountSettingsCompanion({
    this.accountKey = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.mergedInto = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountSettingsCompanion.insert({
    required String accountKey,
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.mergedInto = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : accountKey = Value(accountKey);
  static Insertable<AccountSettingsRow> custom({
    Expression<String>? accountKey,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? mergedInto,
    Expression<bool>? isHidden,
    Expression<int>? creditLimitMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountKey != null) 'account_key': accountKey,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (mergedInto != null) 'merged_into': mergedInto,
      if (isHidden != null) 'is_hidden': isHidden,
      if (creditLimitMinor != null) 'credit_limit_minor': creditLimitMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountSettingsCompanion copyWith({
    Value<String>? accountKey,
    Value<String?>? name,
    Value<AccountType?>? type,
    Value<String?>? mergedInto,
    Value<bool>? isHidden,
    Value<int?>? creditLimitMinor,
    Value<int>? rowid,
  }) {
    return AccountSettingsCompanion(
      accountKey: accountKey ?? this.accountKey,
      name: name ?? this.name,
      type: type ?? this.type,
      mergedInto: mergedInto ?? this.mergedInto,
      isHidden: isHidden ?? this.isHidden,
      creditLimitMinor: creditLimitMinor ?? this.creditLimitMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountKey.present) {
      map['account_key'] = Variable<String>(accountKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>($AccountSettingsTable.$convertertypen.toSql(type.value));
    }
    if (mergedInto.present) {
      map['merged_into'] = Variable<String>(mergedInto.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (creditLimitMinor.present) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountSettingsCompanion(')
          ..write('accountKey: $accountKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('mergedInto: $mergedInto, ')
          ..write('isHidden: $isHidden, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportStatesTable extends ImportStates with TableInfo<$ImportStatesTable, ImportState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _importedUpToMeta = const VerificationMeta('importedUpTo');
  @override
  late final GeneratedColumn<DateTime> importedUpTo = GeneratedColumn<DateTime>(
    'imported_up_to',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parserVersionMeta = const VerificationMeta('parserVersion');
  @override
  late final GeneratedColumn<int> parserVersion = GeneratedColumn<int>(
    'parser_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, importedUpTo, parserVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('imported_up_to')) {
      context.handle(
        _importedUpToMeta,
        importedUpTo.isAcceptableOrUnknown(data['imported_up_to']!, _importedUpToMeta),
      );
    } else if (isInserting) {
      context.missing(_importedUpToMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(data['parser_version']!, _parserVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportState(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      importedUpTo: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_up_to'],
      )!,
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parser_version'],
      )!,
    );
  }

  @override
  $ImportStatesTable createAlias(String alias) {
    return $ImportStatesTable(attachedDatabase, alias);
  }
}

class ImportState extends DataClass implements Insertable<ImportState> {
  final int id;
  final DateTime importedUpTo;
  final int parserVersion;
  const ImportState({required this.id, required this.importedUpTo, required this.parserVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['imported_up_to'] = Variable<DateTime>(importedUpTo);
    map['parser_version'] = Variable<int>(parserVersion);
    return map;
  }

  ImportStatesCompanion toCompanion(bool nullToAbsent) {
    return ImportStatesCompanion(
      id: Value(id),
      importedUpTo: Value(importedUpTo),
      parserVersion: Value(parserVersion),
    );
  }

  factory ImportState.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportState(
      id: serializer.fromJson<int>(json['id']),
      importedUpTo: serializer.fromJson<DateTime>(json['importedUpTo']),
      parserVersion: serializer.fromJson<int>(json['parserVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'importedUpTo': serializer.toJson<DateTime>(importedUpTo),
      'parserVersion': serializer.toJson<int>(parserVersion),
    };
  }

  ImportState copyWith({int? id, DateTime? importedUpTo, int? parserVersion}) => ImportState(
    id: id ?? this.id,
    importedUpTo: importedUpTo ?? this.importedUpTo,
    parserVersion: parserVersion ?? this.parserVersion,
  );
  ImportState copyWithCompanion(ImportStatesCompanion data) {
    return ImportState(
      id: data.id.present ? data.id.value : this.id,
      importedUpTo: data.importedUpTo.present ? data.importedUpTo.value : this.importedUpTo,
      parserVersion: data.parserVersion.present ? data.parserVersion.value : this.parserVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportState(')
          ..write('id: $id, ')
          ..write('importedUpTo: $importedUpTo, ')
          ..write('parserVersion: $parserVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, importedUpTo, parserVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportState &&
          other.id == this.id &&
          other.importedUpTo == this.importedUpTo &&
          other.parserVersion == this.parserVersion);
}

class ImportStatesCompanion extends UpdateCompanion<ImportState> {
  final Value<int> id;
  final Value<DateTime> importedUpTo;
  final Value<int> parserVersion;
  const ImportStatesCompanion({
    this.id = const Value.absent(),
    this.importedUpTo = const Value.absent(),
    this.parserVersion = const Value.absent(),
  });
  ImportStatesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime importedUpTo,
    required int parserVersion,
  }) : importedUpTo = Value(importedUpTo),
       parserVersion = Value(parserVersion);
  static Insertable<ImportState> custom({
    Expression<int>? id,
    Expression<DateTime>? importedUpTo,
    Expression<int>? parserVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (importedUpTo != null) 'imported_up_to': importedUpTo,
      if (parserVersion != null) 'parser_version': parserVersion,
    });
  }

  ImportStatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? importedUpTo,
    Value<int>? parserVersion,
  }) {
    return ImportStatesCompanion(
      id: id ?? this.id,
      importedUpTo: importedUpTo ?? this.importedUpTo,
      parserVersion: parserVersion ?? this.parserVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (importedUpTo.present) {
      map['imported_up_to'] = Variable<DateTime>(importedUpTo.value);
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<int>(parserVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportStatesCompanion(')
          ..write('id: $id, ')
          ..write('importedUpTo: $importedUpTo, ')
          ..write('parserVersion: $parserVersion')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $MerchantCategoriesTable merchantCategories = $MerchantCategoriesTable(this);
  late final $BalanceReportsTable balanceReports = $BalanceReportsTable(this);
  late final $AccountSettingsTable accountSettings = $AccountSettingsTable(this);
  late final $ImportStatesTable importStates = $ImportStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    merchantCategories,
    balanceReports,
    accountSettings,
    importStates,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion Function({
  Value<int> id,
  required int amountMinor,
  required String currency,
  required Direction direction,
  required TransactionKind kind,
  Value<String?> merchant,
  Value<String?> account,
  Value<String?> reference,
  required DateTime occurredAt,
  required bool needsReview,
  required TransactionSource source,
  Value<String?> smsId,
  Value<String?> sender,
  required DateTime receivedAt,
  Value<String?> template,
  Value<String?> bank,
  Value<AccountType?> accountType,
  Value<String?> linkedCard,
  Value<int?> balanceMinor,
  Value<Category?> ownCategory,
  Value<Category?> wordingCategory,
  Value<int?> ownDuplicateOf,
  Value<int?> duplicateOf,
  Value<int?> relatedTo,
  Value<bool> isSelfTransfer,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion Function({
  Value<int> id,
  Value<int> amountMinor,
  Value<String> currency,
  Value<Direction> direction,
  Value<TransactionKind> kind,
  Value<String?> merchant,
  Value<String?> account,
  Value<String?> reference,
  Value<DateTime> occurredAt,
  Value<bool> needsReview,
  Value<TransactionSource> source,
  Value<String?> smsId,
  Value<String?> sender,
  Value<DateTime> receivedAt,
  Value<String?> template,
  Value<String?> bank,
  Value<AccountType?> accountType,
  Value<String?> linkedCard,
  Value<int?> balanceMinor,
  Value<Category?> ownCategory,
  Value<Category?> wordingCategory,
  Value<int?> ownDuplicateOf,
  Value<int?> duplicateOf,
  Value<int?> relatedTo,
  Value<bool> isSelfTransfer,
});

class $$TransactionsTableFilterComposer extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Direction, Direction, String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionKind, TransactionKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get needsReview =>
      $composableBuilder(column: $table.needsReview, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TransactionSource, TransactionSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AccountType?, AccountType, String> get accountType =>
      $composableBuilder(
        column: $table.accountType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Category?, Category, String> get ownCategory => $composableBuilder(
    column: $table.ownCategory,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Category?, Category, String> get wordingCategory =>
      $composableBuilder(
        column: $table.wordingCategory,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get ownDuplicateOf =>
      $composableBuilder(column: $table.ownDuplicateOf, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duplicateOf =>
      $composableBuilder(column: $table.duplicateOf, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get relatedTo =>
      $composableBuilder(column: $table.relatedTo, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSelfTransfer =>
      $composableBuilder(column: $table.isSelfTransfer, builder: (column) => ColumnFilters(column));
}

class $$TransactionsTableOrderingComposer extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get needsReview =>
      $composableBuilder(column: $table.needsReview, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountType =>
      $composableBuilder(column: $table.accountType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownCategory =>
      $composableBuilder(column: $table.ownCategory, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wordingCategory => $composableBuilder(
    column: $table.wordingCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownDuplicateOf => $composableBuilder(
    column: $table.ownDuplicateOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duplicateOf =>
      $composableBuilder(column: $table.duplicateOf, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get relatedTo =>
      $composableBuilder(column: $table.relatedTo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSelfTransfer => $composableBuilder(
    column: $table.isSelfTransfer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Direction, String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<bool> get needsReview =>
      $composableBuilder(column: $table.needsReview, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => column);

  GeneratedColumn<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountType?, String> get accountType =>
      $composableBuilder(column: $table.accountType, builder: (column) => column);

  GeneratedColumn<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Category?, String> get ownCategory =>
      $composableBuilder(column: $table.ownCategory, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Category?, String> get wordingCategory =>
      $composableBuilder(column: $table.wordingCategory, builder: (column) => column);

  GeneratedColumn<int> get ownDuplicateOf =>
      $composableBuilder(column: $table.ownDuplicateOf, builder: (column) => column);

  GeneratedColumn<int> get duplicateOf =>
      $composableBuilder(column: $table.duplicateOf, builder: (column) => column);

  GeneratedColumn<int> get relatedTo =>
      $composableBuilder(column: $table.relatedTo, builder: (column) => column);

  GeneratedColumn<bool> get isSelfTransfer =>
      $composableBuilder(column: $table.isSelfTransfer, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          SavedTransaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (SavedTransaction, BaseReferences<_$AppDatabase, $TransactionsTable, SavedTransaction>),
          SavedTransaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<Direction> direction = const Value.absent(),
                Value<TransactionKind> kind = const Value.absent(),
                Value<String?> merchant = const Value.absent(),
                Value<String?> account = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<TransactionSource> source = const Value.absent(),
                Value<String?> smsId = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String?> template = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<AccountType?> accountType = const Value.absent(),
                Value<String?> linkedCard = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<Category?> ownCategory = const Value.absent(),
                Value<Category?> wordingCategory = const Value.absent(),
                Value<int?> ownDuplicateOf = const Value.absent(),
                Value<int?> duplicateOf = const Value.absent(),
                Value<int?> relatedTo = const Value.absent(),
                Value<bool> isSelfTransfer = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                amountMinor: amountMinor,
                currency: currency,
                direction: direction,
                kind: kind,
                merchant: merchant,
                account: account,
                reference: reference,
                occurredAt: occurredAt,
                needsReview: needsReview,
                source: source,
                smsId: smsId,
                sender: sender,
                receivedAt: receivedAt,
                template: template,
                bank: bank,
                accountType: accountType,
                linkedCard: linkedCard,
                balanceMinor: balanceMinor,
                ownCategory: ownCategory,
                wordingCategory: wordingCategory,
                ownDuplicateOf: ownDuplicateOf,
                duplicateOf: duplicateOf,
                relatedTo: relatedTo,
                isSelfTransfer: isSelfTransfer,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amountMinor,
                required String currency,
                required Direction direction,
                required TransactionKind kind,
                Value<String?> merchant = const Value.absent(),
                Value<String?> account = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                required DateTime occurredAt,
                required bool needsReview,
                required TransactionSource source,
                Value<String?> smsId = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                required DateTime receivedAt,
                Value<String?> template = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<AccountType?> accountType = const Value.absent(),
                Value<String?> linkedCard = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<Category?> ownCategory = const Value.absent(),
                Value<Category?> wordingCategory = const Value.absent(),
                Value<int?> ownDuplicateOf = const Value.absent(),
                Value<int?> duplicateOf = const Value.absent(),
                Value<int?> relatedTo = const Value.absent(),
                Value<bool> isSelfTransfer = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                amountMinor: amountMinor,
                currency: currency,
                direction: direction,
                kind: kind,
                merchant: merchant,
                account: account,
                reference: reference,
                occurredAt: occurredAt,
                needsReview: needsReview,
                source: source,
                smsId: smsId,
                sender: sender,
                receivedAt: receivedAt,
                template: template,
                bank: bank,
                accountType: accountType,
                linkedCard: linkedCard,
                balanceMinor: balanceMinor,
                ownCategory: ownCategory,
                wordingCategory: wordingCategory,
                ownDuplicateOf: ownDuplicateOf,
                duplicateOf: duplicateOf,
                relatedTo: relatedTo,
                isSelfTransfer: isSelfTransfer,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, SavedTransaction>(table),
                  BaseReferences<_$AppDatabase, $TransactionsTable, SavedTransaction>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      SavedTransaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (SavedTransaction, BaseReferences<_$AppDatabase, $TransactionsTable, SavedTransaction>),
      SavedTransaction,
      PrefetchHooks Function()
    >;
typedef $$MerchantCategoriesTableCreateCompanionBuilder = MerchantCategoriesCompanion Function({
  required String merchant,
  required Category category,
  Value<int> rowid,
});
typedef $$MerchantCategoriesTableUpdateCompanionBuilder = MerchantCategoriesCompanion Function({
  Value<String> merchant,
  Value<Category> category,
  Value<int> rowid,
});

class $$MerchantCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Category, Category, String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$MerchantCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));
}

class $$MerchantCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Category, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);
}

class $$MerchantCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MerchantCategoriesTable,
          MerchantCategory,
          $$MerchantCategoriesTableFilterComposer,
          $$MerchantCategoriesTableOrderingComposer,
          $$MerchantCategoriesTableAnnotationComposer,
          $$MerchantCategoriesTableCreateCompanionBuilder,
          $$MerchantCategoriesTableUpdateCompanionBuilder,
          (
            MerchantCategory,
            BaseReferences<_$AppDatabase, $MerchantCategoriesTable, MerchantCategory>,
          ),
          MerchantCategory,
          PrefetchHooks Function()
        > {
  $$MerchantCategoriesTableTableManager(_$AppDatabase db, $MerchantCategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> merchant = const Value.absent(),
            Value<Category> category = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MerchantCategoriesCompanion(merchant: merchant, category: category, rowid: rowid),
          createCompanionCallback:
              ({
                required String merchant,
                required Category category,
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoriesCompanion.insert(
                merchant: merchant,
                category: category,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MerchantCategoriesTable, MerchantCategory>(table),
                  BaseReferences<_$AppDatabase, $MerchantCategoriesTable, MerchantCategory>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MerchantCategoriesTable,
      MerchantCategory,
      $$MerchantCategoriesTableFilterComposer,
      $$MerchantCategoriesTableOrderingComposer,
      $$MerchantCategoriesTableAnnotationComposer,
      $$MerchantCategoriesTableCreateCompanionBuilder,
      $$MerchantCategoriesTableUpdateCompanionBuilder,
      (MerchantCategory, BaseReferences<_$AppDatabase, $MerchantCategoriesTable, MerchantCategory>),
      MerchantCategory,
      PrefetchHooks Function()
    >;
typedef $$BalanceReportsTableCreateCompanionBuilder = BalanceReportsCompanion Function({
  required String smsId,
  required DateTime receivedAt,
  Value<String?> bank,
  Value<String?> account,
  Value<AccountType?> accountType,
  Value<String?> linkedCard,
  required int balanceMinor,
  Value<int> rowid,
});
typedef $$BalanceReportsTableUpdateCompanionBuilder = BalanceReportsCompanion Function({
  Value<String> smsId,
  Value<DateTime> receivedAt,
  Value<String?> bank,
  Value<String?> account,
  Value<AccountType?> accountType,
  Value<String?> linkedCard,
  Value<int> balanceMinor,
  Value<int> rowid,
});

class $$BalanceReportsTableFilterComposer extends Composer<_$AppDatabase, $BalanceReportsTable> {
  $$BalanceReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AccountType?, AccountType, String> get accountType =>
      $composableBuilder(
        column: $table.accountType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => ColumnFilters(column));
}

class $$BalanceReportsTableOrderingComposer extends Composer<_$AppDatabase, $BalanceReportsTable> {
  $$BalanceReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountType =>
      $composableBuilder(column: $table.accountType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => ColumnOrderings(column));
}

class $$BalanceReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BalanceReportsTable> {
  $$BalanceReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountType?, String> get accountType =>
      $composableBuilder(column: $table.accountType, builder: (column) => column);

  GeneratedColumn<String> get linkedCard =>
      $composableBuilder(column: $table.linkedCard, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor =>
      $composableBuilder(column: $table.balanceMinor, builder: (column) => column);
}

class $$BalanceReportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BalanceReportsTable,
          BalanceReport,
          $$BalanceReportsTableFilterComposer,
          $$BalanceReportsTableOrderingComposer,
          $$BalanceReportsTableAnnotationComposer,
          $$BalanceReportsTableCreateCompanionBuilder,
          $$BalanceReportsTableUpdateCompanionBuilder,
          (BalanceReport, BaseReferences<_$AppDatabase, $BalanceReportsTable, BalanceReport>),
          BalanceReport,
          PrefetchHooks Function()
        > {
  $$BalanceReportsTableTableManager(_$AppDatabase db, $BalanceReportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BalanceReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BalanceReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BalanceReportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> smsId = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<String?> account = const Value.absent(),
                Value<AccountType?> accountType = const Value.absent(),
                Value<String?> linkedCard = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BalanceReportsCompanion(
                smsId: smsId,
                receivedAt: receivedAt,
                bank: bank,
                account: account,
                accountType: accountType,
                linkedCard: linkedCard,
                balanceMinor: balanceMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String smsId,
                required DateTime receivedAt,
                Value<String?> bank = const Value.absent(),
                Value<String?> account = const Value.absent(),
                Value<AccountType?> accountType = const Value.absent(),
                Value<String?> linkedCard = const Value.absent(),
                required int balanceMinor,
                Value<int> rowid = const Value.absent(),
              }) => BalanceReportsCompanion.insert(
                smsId: smsId,
                receivedAt: receivedAt,
                bank: bank,
                account: account,
                accountType: accountType,
                linkedCard: linkedCard,
                balanceMinor: balanceMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BalanceReportsTable, BalanceReport>(table),
                  BaseReferences<_$AppDatabase, $BalanceReportsTable, BalanceReport>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BalanceReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BalanceReportsTable,
      BalanceReport,
      $$BalanceReportsTableFilterComposer,
      $$BalanceReportsTableOrderingComposer,
      $$BalanceReportsTableAnnotationComposer,
      $$BalanceReportsTableCreateCompanionBuilder,
      $$BalanceReportsTableUpdateCompanionBuilder,
      (BalanceReport, BaseReferences<_$AppDatabase, $BalanceReportsTable, BalanceReport>),
      BalanceReport,
      PrefetchHooks Function()
    >;
typedef $$AccountSettingsTableCreateCompanionBuilder = AccountSettingsCompanion Function({
  required String accountKey,
  Value<String?> name,
  Value<AccountType?> type,
  Value<String?> mergedInto,
  Value<bool> isHidden,
  Value<int?> creditLimitMinor,
  Value<int> rowid,
});
typedef $$AccountSettingsTableUpdateCompanionBuilder = AccountSettingsCompanion Function({
  Value<String> accountKey,
  Value<String?> name,
  Value<AccountType?> type,
  Value<String?> mergedInto,
  Value<bool> isHidden,
  Value<int?> creditLimitMinor,
  Value<int> rowid,
});

class $$AccountSettingsTableFilterComposer extends Composer<_$AppDatabase, $AccountSettingsTable> {
  $$AccountSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountKey =>
      $composableBuilder(column: $table.accountKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AccountType?, AccountType, String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get mergedInto =>
      $composableBuilder(column: $table.mergedInto, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountSettingsTable> {
  $$AccountSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountKey =>
      $composableBuilder(column: $table.accountKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mergedInto =>
      $composableBuilder(column: $table.mergedInto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountSettingsTable> {
  $$AccountSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountKey =>
      $composableBuilder(column: $table.accountKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountType?, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get mergedInto =>
      $composableBuilder(column: $table.mergedInto, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<int> get creditLimitMinor =>
      $composableBuilder(column: $table.creditLimitMinor, builder: (column) => column);
}

class $$AccountSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountSettingsTable,
          AccountSettingsRow,
          $$AccountSettingsTableFilterComposer,
          $$AccountSettingsTableOrderingComposer,
          $$AccountSettingsTableAnnotationComposer,
          $$AccountSettingsTableCreateCompanionBuilder,
          $$AccountSettingsTableUpdateCompanionBuilder,
          (
            AccountSettingsRow,
            BaseReferences<_$AppDatabase, $AccountSettingsTable, AccountSettingsRow>,
          ),
          AccountSettingsRow,
          PrefetchHooks Function()
        > {
  $$AccountSettingsTableTableManager(_$AppDatabase db, $AccountSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountKey = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<AccountType?> type = const Value.absent(),
                Value<String?> mergedInto = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountSettingsCompanion(
                accountKey: accountKey,
                name: name,
                type: type,
                mergedInto: mergedInto,
                isHidden: isHidden,
                creditLimitMinor: creditLimitMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountKey,
                Value<String?> name = const Value.absent(),
                Value<AccountType?> type = const Value.absent(),
                Value<String?> mergedInto = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountSettingsCompanion.insert(
                accountKey: accountKey,
                name: name,
                type: type,
                mergedInto: mergedInto,
                isHidden: isHidden,
                creditLimitMinor: creditLimitMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountSettingsTable, AccountSettingsRow>(table),
                  BaseReferences<_$AppDatabase, $AccountSettingsTable, AccountSettingsRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountSettingsTable,
      AccountSettingsRow,
      $$AccountSettingsTableFilterComposer,
      $$AccountSettingsTableOrderingComposer,
      $$AccountSettingsTableAnnotationComposer,
      $$AccountSettingsTableCreateCompanionBuilder,
      $$AccountSettingsTableUpdateCompanionBuilder,
      (
        AccountSettingsRow,
        BaseReferences<_$AppDatabase, $AccountSettingsTable, AccountSettingsRow>,
      ),
      AccountSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$ImportStatesTableCreateCompanionBuilder = ImportStatesCompanion Function({
  Value<int> id,
  required DateTime importedUpTo,
  required int parserVersion,
});
typedef $$ImportStatesTableUpdateCompanionBuilder = ImportStatesCompanion Function({
  Value<int> id,
  Value<DateTime> importedUpTo,
  Value<int> parserVersion,
});

class $$ImportStatesTableFilterComposer extends Composer<_$AppDatabase, $ImportStatesTable> {
  $$ImportStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get importedUpTo =>
      $composableBuilder(column: $table.importedUpTo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get parserVersion =>
      $composableBuilder(column: $table.parserVersion, builder: (column) => ColumnFilters(column));
}

class $$ImportStatesTableOrderingComposer extends Composer<_$AppDatabase, $ImportStatesTable> {
  $$ImportStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get importedUpTo =>
      $composableBuilder(column: $table.importedUpTo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportStatesTableAnnotationComposer extends Composer<_$AppDatabase, $ImportStatesTable> {
  $$ImportStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get importedUpTo =>
      $composableBuilder(column: $table.importedUpTo, builder: (column) => column);

  GeneratedColumn<int> get parserVersion =>
      $composableBuilder(column: $table.parserVersion, builder: (column) => column);
}

class $$ImportStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportStatesTable,
          ImportState,
          $$ImportStatesTableFilterComposer,
          $$ImportStatesTableOrderingComposer,
          $$ImportStatesTableAnnotationComposer,
          $$ImportStatesTableCreateCompanionBuilder,
          $$ImportStatesTableUpdateCompanionBuilder,
          (ImportState, BaseReferences<_$AppDatabase, $ImportStatesTable, ImportState>),
          ImportState,
          PrefetchHooks Function()
        > {
  $$ImportStatesTableTableManager(_$AppDatabase db, $ImportStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ImportStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ImportStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> importedUpTo = const Value.absent(),
                Value<int> parserVersion = const Value.absent(),
              }) => ImportStatesCompanion(
                id: id,
                importedUpTo: importedUpTo,
                parserVersion: parserVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime importedUpTo,
                required int parserVersion,
              }) => ImportStatesCompanion.insert(
                id: id,
                importedUpTo: importedUpTo,
                parserVersion: parserVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportStatesTable, ImportState>(table),
                  BaseReferences<_$AppDatabase, $ImportStatesTable, ImportState>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportStatesTable,
      ImportState,
      $$ImportStatesTableFilterComposer,
      $$ImportStatesTableOrderingComposer,
      $$ImportStatesTableAnnotationComposer,
      $$ImportStatesTableCreateCompanionBuilder,
      $$ImportStatesTableUpdateCompanionBuilder,
      (ImportState, BaseReferences<_$AppDatabase, $ImportStatesTable, ImportState>),
      ImportState,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$MerchantCategoriesTableTableManager get merchantCategories =>
      $$MerchantCategoriesTableTableManager(_db, _db.merchantCategories);
  $$BalanceReportsTableTableManager get balanceReports =>
      $$BalanceReportsTableTableManager(_db, _db.balanceReports);
  $$AccountSettingsTableTableManager get accountSettings =>
      $$AccountSettingsTableTableManager(_db, _db.accountSettings);
  $$ImportStatesTableTableManager get importStates =>
      $$ImportStatesTableTableManager(_db, _db.importStates);
}

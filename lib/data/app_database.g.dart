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
    ownCategory,
    wordingCategory,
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

  /// What the owner chose for this transaction only.
  final Category? ownCategory;

  /// From categoryFromWording, saved because the message text isn't.
  final Category? wordingCategory;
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
    this.ownCategory,
    this.wordingCategory,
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
      ownCategory: ownCategory == null && nullToAbsent ? const Value.absent() : Value(ownCategory),
      wordingCategory: wordingCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(wordingCategory),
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
      ownCategory: $TransactionsTable.$converterownCategoryn.fromJson(
        serializer.fromJson<String?>(json['ownCategory']),
      ),
      wordingCategory: $TransactionsTable.$converterwordingCategoryn.fromJson(
        serializer.fromJson<String?>(json['wordingCategory']),
      ),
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
      'ownCategory': serializer.toJson<String?>(
        $TransactionsTable.$converterownCategoryn.toJson(ownCategory),
      ),
      'wordingCategory': serializer.toJson<String?>(
        $TransactionsTable.$converterwordingCategoryn.toJson(wordingCategory),
      ),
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
    Value<Category?> ownCategory = const Value.absent(),
    Value<Category?> wordingCategory = const Value.absent(),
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
    ownCategory: ownCategory.present ? ownCategory.value : this.ownCategory,
    wordingCategory: wordingCategory.present ? wordingCategory.value : this.wordingCategory,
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
      ownCategory: data.ownCategory.present ? data.ownCategory.value : this.ownCategory,
      wordingCategory: data.wordingCategory.present
          ? data.wordingCategory.value
          : this.wordingCategory,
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
          ..write('ownCategory: $ownCategory, ')
          ..write('wordingCategory: $wordingCategory, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('relatedTo: $relatedTo, ')
          ..write('isSelfTransfer: $isSelfTransfer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
    ownCategory,
    wordingCategory,
    duplicateOf,
    relatedTo,
    isSelfTransfer,
  );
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
          other.ownCategory == this.ownCategory &&
          other.wordingCategory == this.wordingCategory &&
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
  final Value<Category?> ownCategory;
  final Value<Category?> wordingCategory;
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
    this.ownCategory = const Value.absent(),
    this.wordingCategory = const Value.absent(),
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
    this.ownCategory = const Value.absent(),
    this.wordingCategory = const Value.absent(),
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
    Expression<String>? ownCategory,
    Expression<String>? wordingCategory,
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
      if (ownCategory != null) 'own_category': ownCategory,
      if (wordingCategory != null) 'wording_category': wordingCategory,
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
    Value<Category?>? ownCategory,
    Value<Category?>? wordingCategory,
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
      ownCategory: ownCategory ?? this.ownCategory,
      wordingCategory: wordingCategory ?? this.wordingCategory,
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
          ..write('ownCategory: $ownCategory, ')
          ..write('wordingCategory: $wordingCategory, ')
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
  late final $ImportStatesTable importStates = $ImportStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    merchantCategories,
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
  Value<Category?> ownCategory,
  Value<Category?> wordingCategory,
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
  Value<Category?> ownCategory,
  Value<Category?> wordingCategory,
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

  ColumnWithTypeConverterFilters<Category?, Category, String> get ownCategory => $composableBuilder(
    column: $table.ownCategory,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Category?, Category, String> get wordingCategory =>
      $composableBuilder(
        column: $table.wordingCategory,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

  ColumnOrderings<String> get ownCategory =>
      $composableBuilder(column: $table.ownCategory, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wordingCategory => $composableBuilder(
    column: $table.wordingCategory,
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

  GeneratedColumnWithTypeConverter<Category?, String> get ownCategory =>
      $composableBuilder(column: $table.ownCategory, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Category?, String> get wordingCategory =>
      $composableBuilder(column: $table.wordingCategory, builder: (column) => column);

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
                Value<Category?> ownCategory = const Value.absent(),
                Value<Category?> wordingCategory = const Value.absent(),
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
                ownCategory: ownCategory,
                wordingCategory: wordingCategory,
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
                Value<Category?> ownCategory = const Value.absent(),
                Value<Category?> wordingCategory = const Value.absent(),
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
                ownCategory: ownCategory,
                wordingCategory: wordingCategory,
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
  $$ImportStatesTableTableManager get importStates =>
      $$ImportStatesTableTableManager(_db, _db.importStates);
}

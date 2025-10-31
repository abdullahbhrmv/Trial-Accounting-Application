enum CollectionPaymentMethod {
  cash,
  bankTransfer,
  creditCard,
  check,
  promissoryNote,
  other,
}

class Collection {
  final int? id;
  final int currentAccountId;
  final String currentAccountName;
  final int? collectedById;
  final String? collectedByName;
  final double amount;
  final DateTime collectionDate;
  final String description;
  final CollectionPaymentMethod paymentMethod;
  final int? referenceDebtId;
  final ReferenceDebtInfo? referenceDebtInfo;
  final DateTime createdAt;

  Collection({
    this.id,
    required this.currentAccountId,
    required this.currentAccountName,
    this.collectedById,
    this.collectedByName,
    required this.amount,
    required this.collectionDate,
    required this.description,
    this.paymentMethod = CollectionPaymentMethod.cash,
    this.referenceDebtId,
    this.referenceDebtInfo,
    required this.createdAt,
  });

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  factory Collection.fromJson(Map<String, dynamic> json) {
    return Collection(
      id: json['id'],
      currentAccountId: json['current_account'] ?? 0,
      currentAccountName: json['current_account_name'] ?? '',
      collectedById: json['collected_by'],
      collectedByName: json['collected_by_name'],
      amount: _parseDouble(json['amount']),
      collectionDate: DateTime.parse(json['collection_date']),
      description: json['description'] ?? '',
      paymentMethod: _parsePaymentMethod(json['payment_method']),
      referenceDebtId: json['reference_debt'],
      referenceDebtInfo: json['reference_debt_info'] != null
          ? ReferenceDebtInfo.fromJson(json['reference_debt_info'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'current_account': currentAccountId,
      'amount': amount,
      'collection_date': collectionDate.toIso8601String().split('T')[0],
      'description': description,
      'payment_method': paymentMethod.name,
      'reference_debt': referenceDebtId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static CollectionPaymentMethod _parsePaymentMethod(String? method) {
    switch (method) {
      case 'Nakit':
      case 'cash':
        return CollectionPaymentMethod.cash;
      case 'Banka Havale':
      case 'bank_transfer':
        return CollectionPaymentMethod.bankTransfer;
      case 'Kredi Kartı':
      case 'credit_card':
        return CollectionPaymentMethod.creditCard;
      case 'Çek':
      case 'check':
        return CollectionPaymentMethod.check;
      case 'Senet':
      case 'promissory_note':
        return CollectionPaymentMethod.promissoryNote;
      case 'Diğer':
      case 'other':
        return CollectionPaymentMethod.other;
      default:
        return CollectionPaymentMethod.cash;
    }
  }

  String get paymentMethodDisplayName {
    switch (paymentMethod) {
      case CollectionPaymentMethod.cash:
        return 'Nakit';
      case CollectionPaymentMethod.bankTransfer:
        return 'Banka Havale';
      case CollectionPaymentMethod.creditCard:
        return 'Kredi Kartı';
      case CollectionPaymentMethod.check:
        return 'Çek';
      case CollectionPaymentMethod.promissoryNote:
        return 'Senet';
      case CollectionPaymentMethod.other:
        return 'Diğer';
    }
  }

  String get formattedAmount {
    return '₺${amount.toStringAsFixed(2)}';
  }

  String get formattedCollectionDate {
    return '${collectionDate.day.toString().padLeft(2, '0')}.${collectionDate.month.toString().padLeft(2, '0')}.${collectionDate.year}';
  }

  String get formattedCreatedAt {
    return '${createdAt.day.toString().padLeft(2, '0')}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.year}';
  }

  Collection copyWith({
    int? id,
    int? currentAccountId,
    String? currentAccountName,
    int? collectedById,
    String? collectedByName,
    double? amount,
    DateTime? collectionDate,
    String? description,
    CollectionPaymentMethod? paymentMethod,
    int? referenceDebtId,
    ReferenceDebtInfo? referenceDebtInfo,
    DateTime? createdAt,
  }) {
    return Collection(
      id: id ?? this.id,
      currentAccountId: currentAccountId ?? this.currentAccountId,
      currentAccountName: currentAccountName ?? this.currentAccountName,
      collectedById: collectedById ?? this.collectedById,
      collectedByName: collectedByName ?? this.collectedByName,
      amount: amount ?? this.amount,
      collectionDate: collectionDate ?? this.collectionDate,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceDebtId: referenceDebtId ?? this.referenceDebtId,
      referenceDebtInfo: referenceDebtInfo ?? this.referenceDebtInfo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Collection && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Collection{id: $id, currentAccountName: $currentAccountName, amount: $amount, collectionDate: $collectionDate}';
  }
}

class ReferenceDebtInfo {
  final int id;
  final String description;
  final double amount;
  final double remainingAmount;

  ReferenceDebtInfo({
    required this.id,
    required this.description,
    required this.amount,
    required this.remainingAmount,
  });

  factory ReferenceDebtInfo.fromJson(Map<String, dynamic> json) {
    return ReferenceDebtInfo(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      amount: Collection._parseDouble(json['amount']),
      remainingAmount: Collection._parseDouble(json['remaining_amount']),
    );
  }

  String get formattedAmount {
    return '₺${amount.toStringAsFixed(2)}';
  }

  String get formattedRemainingAmount {
    return '₺${remainingAmount.toStringAsFixed(2)}';
  }
}

class OutstandingDebt {
  final int id;
  final CurrentAccountInfo currentAccount;
  final String description;
  final double amount;
  final double remainingAmount;
  final DateTime dueDate;
  final int daysOverdue;

  OutstandingDebt({
    required this.id,
    required this.currentAccount,
    required this.description,
    required this.amount,
    required this.remainingAmount,
    required this.dueDate,
    required this.daysOverdue,
  });

  factory OutstandingDebt.fromJson(Map<String, dynamic> json) {
    return OutstandingDebt(
      id: json['id'] ?? 0,
      currentAccount: CurrentAccountInfo.fromJson(json['current_account'] ?? {}),
      description: json['description'] ?? '',
      amount: Collection._parseDouble(json['amount']),
      remainingAmount: Collection._parseDouble(json['remaining_amount']),
      dueDate: DateTime.parse(json['due_date']),
      daysOverdue: json['days_overdue'] ?? 0,
    );
  }

  String get formattedAmount {
    return '₺${amount.toStringAsFixed(2)}';
  }

  String get formattedRemainingAmount {
    return '₺${remainingAmount.toStringAsFixed(2)}';
  }

  String get formattedDueDate {
    return '${dueDate.day.toString().padLeft(2, '0')}.${dueDate.month.toString().padLeft(2, '0')}.${dueDate.year}';
  }

  bool get isOverdue => daysOverdue > 0;
}

class CurrentAccountInfo {
  final int id;
  final String name;

  CurrentAccountInfo({
    required this.id,
    required this.name,
  });

  factory CurrentAccountInfo.fromJson(Map<String, dynamic> json) {
    return CurrentAccountInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class CollectionSummary {
  final int totalCollections;
  final double totalAmount;
  final double averageAmount;
  final List<PaymentMethodSummary> paymentMethods;
  final List<DailyCollection> dailyCollections;

  CollectionSummary({
    required this.totalCollections,
    required this.totalAmount,
    required this.averageAmount,
    required this.paymentMethods,
    required this.dailyCollections,
  });

  factory CollectionSummary.fromJson(Map<String, dynamic> json) {
    final paymentMethods = (json['payment_methods'] as List?)
        ?.map((pm) => PaymentMethodSummary.fromJson(pm))
        .toList() ?? [];

    final dailyCollections = (json['daily_collections'] as List?)
        ?.map((dc) => DailyCollection.fromJson(dc))
        .toList() ?? [];

    return CollectionSummary(
      totalCollections: json['total_collections'] ?? 0,
      totalAmount: Collection._parseDouble(json['total_amount']),
      averageAmount: Collection._parseDouble(json['average_amount']),
      paymentMethods: paymentMethods,
      dailyCollections: dailyCollections,
    );
  }

  String get formattedTotalAmount {
    return '₺${totalAmount.toStringAsFixed(2)}';
  }

  String get formattedAverageAmount {
    return '₺${averageAmount.toStringAsFixed(2)}';
  }
}

class PaymentMethodSummary {
  final String paymentMethod;
  final double totalAmount;
  final int collectionCount;

  PaymentMethodSummary({
    required this.paymentMethod,
    required this.totalAmount,
    required this.collectionCount,
  });

  factory PaymentMethodSummary.fromJson(Map<String, dynamic> json) {
    return PaymentMethodSummary(
      paymentMethod: json['payment_method'] ?? '',
      totalAmount: Collection._parseDouble(json['total_amount']),
      collectionCount: json['collection_count'] ?? 0,
    );
  }

  String get formattedTotalAmount {
    return '₺${totalAmount.toStringAsFixed(2)}';
  }
}

class DailyCollection {
  final DateTime collectionDate;
  final double dailyAmount;
  final int dailyCount;

  DailyCollection({
    required this.collectionDate,
    required this.dailyAmount,
    required this.dailyCount,
  });

  factory DailyCollection.fromJson(Map<String, dynamic> json) {
    return DailyCollection(
      collectionDate: DateTime.parse(json['collection_date']),
      dailyAmount: Collection._parseDouble(json['daily_amount']),
      dailyCount: json['daily_count'] ?? 0,
    );
  }

  String get formattedDailyAmount {
    return '₺${dailyAmount.toStringAsFixed(2)}';
  }

  String get formattedCollectionDate {
    return '${collectionDate.day.toString().padLeft(2, '0')}.${collectionDate.month.toString().padLeft(2, '0')}.${collectionDate.year}';
  }
}

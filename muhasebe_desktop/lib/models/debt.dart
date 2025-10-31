enum DebtStatus {
  pending,
  paid,
}

enum DebtPaymentMethod {
  nakit,
  bankaHavale,
  krediKarti,
  cek,
  senet,
  diger,
}

class Debt {
  final int? id;
  final int currentAccountId;
  final String currentAccountName;
  final double amount;
  final double paidAmount;
  final double remainingAmount;
  final String description;
  final String? referenceNumber;
  final DateTime dueDate;
  final DebtStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<DebtPayment>? payments;

  Debt({
    this.id,
    required this.currentAccountId,
    required this.currentAccountName,
    required this.amount,
    this.paidAmount = 0.0,
    required this.remainingAmount,
    required this.description,
    this.referenceNumber,
    required this.dueDate,
    this.status = DebtStatus.pending,
    required this.createdAt,
    required this.updatedAt,
    this.payments,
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

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'],
      currentAccountId: json['current_account'] ?? 0,
      currentAccountName: json['current_account_name'] ?? '',
      amount: _parseDouble(json['amount']),
      paidAmount: _parseDouble(json['paid_amount']),
      remainingAmount: _parseDouble(json['remaining_amount']),
      description: json['description'] ?? '',
      referenceNumber: json['reference_number'],
      dueDate: DateTime.parse(json['due_date']),
      status: _parseDebtStatus(json['status']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      payments: json['payments'] != null 
          ? (json['payments'] as List).map((p) => DebtPayment.fromJson(p)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'current_account': currentAccountId,
      'amount': amount,
      'paid_amount': paidAmount,
      'remaining_amount': remainingAmount,
      'description': description,
      'reference_number': referenceNumber,
      'due_date': dueDate.toIso8601String().split('T')[0],
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DebtStatus _parseDebtStatus(String? status) {
    switch (status) {
      case 'pending':
      case 'partial': // Treat partial as pending
        return DebtStatus.pending;
      case 'paid':
        return DebtStatus.paid;
      case 'cancelled': // Treat cancelled as pending
        return DebtStatus.pending;
      default:
        return DebtStatus.pending;
    }
  }

  String get statusDisplayName {
    switch (status) {
      case DebtStatus.pending:
        return 'Beklemede';
      case DebtStatus.paid:
        return 'Ödenmiş';
    }
  }

  String get formattedAmount {
    return '₺${amount.toStringAsFixed(2)}';
  }

  String get formattedPaidAmount {
    return '₺${paidAmount.toStringAsFixed(2)}';
  }

  String get formattedRemainingAmount {
    return '₺${remainingAmount.toStringAsFixed(2)}';
  }

  String get formattedDueDate {
    return '${dueDate.day.toString().padLeft(2, '0')}.${dueDate.month.toString().padLeft(2, '0')}.${dueDate.year}';
  }

  // Son ödeme tarihi
  DateTime? get lastPaymentDate {
    if (payments == null || payments!.isEmpty) return null;
    return payments!.map((p) => p.paymentDate).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  String? get formattedLastPaymentDate {
    if (lastPaymentDate == null) return null;
    return '${lastPaymentDate!.day.toString().padLeft(2, '0')}.${lastPaymentDate!.month.toString().padLeft(2, '0')}.${lastPaymentDate!.year}';
  }

  bool get isOverdue {
    return DateTime.now().isAfter(dueDate) && status != DebtStatus.paid;
  }

  int get daysUntilDue {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    return difference.inDays;
  }

  Debt copyWith({
    int? id,
    int? currentAccountId,
    String? currentAccountName,
    double? amount,
    double? paidAmount,
    double? remainingAmount,
    String? description,
    String? referenceNumber,
    DateTime? dueDate,
    DebtStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<DebtPayment>? payments,
  }) {
    return Debt(
      id: id ?? this.id,
      currentAccountId: currentAccountId ?? this.currentAccountId,
      currentAccountName: currentAccountName ?? this.currentAccountName,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      description: description ?? this.description,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      payments: payments ?? this.payments,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Debt && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Debt{id: $id, currentAccountName: $currentAccountName, amount: $amount, status: $status}';
  }
}

class DebtPayment {
  final int? id;
  final int debtId;
  final double amount;
  final DateTime paymentDate;
  final String? description;
  final DebtPaymentMethod paymentMethod;
  final DateTime createdAt;

  DebtPayment({
    this.id,
    required this.debtId,
    required this.amount,
    required this.paymentDate,
    this.description,
    this.paymentMethod = DebtPaymentMethod.nakit,
    required this.createdAt,
  });

  factory DebtPayment.fromJson(Map<String, dynamic> json) {
    return DebtPayment(
      id: json['id'],
      debtId: json['debt'] ?? 0,
      amount: Debt._parseDouble(json['amount']),
      paymentDate: DateTime.parse(json['payment_date']),
      description: json['description'],
      paymentMethod: _parsePaymentMethod(json['payment_method']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'debt': debtId,
      'amount': amount,
      'payment_date': paymentDate.toIso8601String().split('T')[0],
      'description': description,
      'payment_method': paymentMethod.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static DebtPaymentMethod _parsePaymentMethod(String? method) {
    switch (method) {
      case 'Nakit':
        return DebtPaymentMethod.nakit;
      case 'Banka Havale':
        return DebtPaymentMethod.bankaHavale;
      case 'Kredi Kartı':
        return DebtPaymentMethod.krediKarti;
      case 'Çek':
        return DebtPaymentMethod.cek;
      case 'Senet':
        return DebtPaymentMethod.senet;
      case 'Diğer':
        return DebtPaymentMethod.diger;
      default:
        return DebtPaymentMethod.nakit;
    }
  }

  String get paymentMethodDisplayName {
    switch (paymentMethod) {
      case DebtPaymentMethod.nakit:
        return 'Nakit';
      case DebtPaymentMethod.bankaHavale:
        return 'Banka Havale';
      case DebtPaymentMethod.krediKarti:
        return 'Kredi Kartı';
      case DebtPaymentMethod.cek:
        return 'Çek';
      case DebtPaymentMethod.senet:
        return 'Senet';
      case DebtPaymentMethod.diger:
        return 'Diğer';
    }
  }

  String get formattedAmount {
    return '₺${amount.toStringAsFixed(2)}';
  }

  String get formattedPaymentDate {
    return '${paymentDate.day.toString().padLeft(2, '0')}.${paymentDate.month.toString().padLeft(2, '0')}.${paymentDate.year}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DebtPayment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'DebtPayment{id: $id, amount: $amount, paymentDate: $paymentDate}';
  }
}
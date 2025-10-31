enum AccountType { customer, supplier, other }

class CurrentAccount {
  final int? id;
  final String name;
  final AccountType accountType;
  final String? taxNumber;
  final String? taxOffice;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? website;
  final String? notes;
  final bool isActive;
  final double totalDebt;
  final double totalPaid;
  final double balance;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CurrentAccount({
    this.id,
    required this.name,
    required this.accountType,
    this.taxNumber,
    this.taxOffice,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    this.website,
    this.notes,
    this.isActive = true,
    this.totalDebt = 0.0,
    this.totalPaid = 0.0,
    this.balance = 0.0,
    this.createdAt,
    this.updatedAt,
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

  factory CurrentAccount.fromJson(Map<String, dynamic> json) {
    return CurrentAccount(
      id: json['id'],
      name: json['name'] ?? '',
      accountType: _parseAccountType(json['account_type']),
      taxNumber: json['tax_number'],
      taxOffice: json['tax_office'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      city: json['city'],
      country: json['country'],
      postalCode: json['postal_code'],
      website: json['website'],
      notes: json['notes'],
      isActive: json['is_active'] ?? true,
      totalDebt: _parseDouble(json['total_debt']),
      totalPaid: _parseDouble(json['total_paid']),
      balance: _parseDouble(json['balance']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'account_type': accountType.name,
      'tax_number': taxNumber,
      'tax_office': taxOffice,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'country': country,
      'postal_code': postalCode,
      'website': website,
      'notes': notes,
      'is_active': isActive,
      'total_debt': totalDebt,
      'total_paid': totalPaid,
      'balance': balance,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static AccountType _parseAccountType(String? type) {
    switch (type) {
      case 'customer':
        return AccountType.customer;
      case 'supplier':
        return AccountType.supplier;
      case 'other':
        return AccountType.other;
      default:
        return AccountType.other;
    }
  }

  String get accountTypeDisplayName {
    switch (accountType) {
      case AccountType.customer:
        return 'Müşteri';
      case AccountType.supplier:
        return 'Tedarikçi';
      case AccountType.other:
        return 'Diğer';
    }
  }

  String get balanceStatus {
    if (balance > 0) {
      return 'Borçlu';
    } else if (balance < 0) {
      return 'Alacaklı';
    } else {
      return 'Sıfır';
    }
  }

  CurrentAccount copyWith({
    int? id,
    String? name,
    AccountType? accountType,
    String? taxNumber,
    String? taxOffice,
    String? phone,
    String? email,
    String? address,
    String? city,
    String? country,
    String? postalCode,
    String? website,
    String? notes,
    bool? isActive,
    double? totalDebt,
    double? totalPaid,
    double? balance,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CurrentAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      taxNumber: taxNumber ?? this.taxNumber,
      taxOffice: taxOffice ?? this.taxOffice,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      website: website ?? this.website,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      totalDebt: totalDebt ?? this.totalDebt,
      totalPaid: totalPaid ?? this.totalPaid,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrentAccount && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'CurrentAccount{id: $id, name: $name, accountType: $accountType, balance: $balance}';
  }
}

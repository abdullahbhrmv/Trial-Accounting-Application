import 'package:flutter/material.dart';
import '../models/collection.dart';
import '../constants/app_constants.dart';

/// Payment method helper class
/// Centralizes repeating code for clean code principles
class PaymentMethodHelper {
  /// Returns the display name of payment method
  static String getDisplayName(CollectionPaymentMethod method) {
    switch (method) {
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

  /// Returns the color of payment method
  static Color getColor(CollectionPaymentMethod method) {
    switch (method) {
      case CollectionPaymentMethod.cash:
        return AppConstants.successColor;
      case CollectionPaymentMethod.bankTransfer:
        return AppConstants.primaryColor;
      case CollectionPaymentMethod.creditCard:
        return Colors.purple;
      case CollectionPaymentMethod.check:
        return AppConstants.warningColor;
      case CollectionPaymentMethod.promissoryNote:
        return AppConstants.errorColor;
      case CollectionPaymentMethod.other:
        return Colors.grey;
    }
  }

  /// Returns the icon of payment method
  static IconData getIcon(CollectionPaymentMethod method) {
    switch (method) {
      case CollectionPaymentMethod.cash:
        return Icons.money;
      case CollectionPaymentMethod.bankTransfer:
        return Icons.account_balance;
      case CollectionPaymentMethod.creditCard:
        return Icons.credit_card;
      case CollectionPaymentMethod.check:
        return Icons.description;
      case CollectionPaymentMethod.promissoryNote:
        return Icons.receipt;
      case CollectionPaymentMethod.other:
        return Icons.more_horiz;
    }
  }

  /// Returns all payment methods as dropdown items
  static List<DropdownMenuItem<CollectionPaymentMethod>> getDropdownItems() {
    return CollectionPaymentMethod.values.map((method) {
      return DropdownMenuItem(
        value: method,
        child: Row(
          children: [
            Icon(getIcon(method), size: AppConstants.iconSizeSmall, color: getColor(method)),
            const SizedBox(width: AppConstants.spacingSmall),
            Text(getDisplayName(method)),
          ],
        ),
      );
    }).toList();
  }
}

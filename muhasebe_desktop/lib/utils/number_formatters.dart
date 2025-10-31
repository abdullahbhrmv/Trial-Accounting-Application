import 'package:flutter/services.dart';

/// Tutar girişi için otomatik formatlayıcı
/// Binlik ayırıcı ve 2 ondalık basamak ekler
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Boşsa olduğu gibi döndür
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Sadece rakam, nokta ve virgül kabul et
    String text = newValue.text.replaceAll(RegExp(r'[^\d.,]'), '');

    // Binlik ayırıcıları kaldır ve virgülü noktaya çevir (ondalık ayırıcı için)
    text = text.replaceAll('.', '').replaceAll(',', '.');

    // Birden fazla nokta varsa sadece ilkini tut
    int dotCount = '.'.allMatches(text).length;
    if (dotCount > 1) {
      int firstDot = text.indexOf('.');
      text = text.substring(0, firstDot + 1) +
          text.substring(firstDot + 1).replaceAll('.', '');
    }

    // Nokta varsa ondalık kontrolü
    if (text.contains('.')) {
      List<String> parts = text.split('.');
      // Ondalık kısım maksimum 2 basamak
      if (parts.length > 1 && parts[1].length > 2) {
        parts[1] = parts[1].substring(0, 2);
        text = '${parts[0]}.${parts[1]}';
      }
    }

    // Maksimum değer kontrolü (15 basamak - DecimalField max_digits)
    String intPart = text.contains('.') ? text.split('.')[0] : text;
    if (intPart.length > 15) {
      return oldValue;
    }

    // Binlik ayırıcı ekle
    String formatted = _formatWithThousandSeparator(text);

    // Cursor pozisyonunu hesapla
    int cursorPosition = formatted.length;

    // Eğer kullanıcı ondalık kısımda yazıyorsa, cursor'ı doğru yere koy
    if (formatted.contains(',')) {
      int oldCommaPos = oldValue.text.indexOf(',');
      int newCommaPos = formatted.indexOf(',');

      if (oldCommaPos >= 0 && newValue.selection.baseOffset > oldCommaPos) {
        // Ondalık kısmın sonuna koy
        cursorPosition = formatted.length;
      } else if (newCommaPos >= 0 && newValue.selection.baseOffset <= oldValue.text.replaceAll('.', '').indexOf(',')) {
        // Tam kısmın sonuna koy (virgülden önce)
        cursorPosition = newCommaPos;
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }

  String _formatWithThousandSeparator(String value) {
    if (value.isEmpty) return value;

    // Nokta varsa ayır
    List<String> parts = value.split('.');
    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    // Tam kısmı binlik ayırıcı ile formatla
    String formatted = '';
    int count = 0;
    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = '.$formatted';
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    // Ondalık kısmı varsa ekle
    if (decimalPart.isNotEmpty) {
      formatted = '$formatted,$decimalPart';
    }

    return formatted;
  }
}

/// Formatlanmış tutarı double'a çevirir
/// Örnek: "1.234,56" -> 1234.56
double parseFormattedAmount(String formattedAmount) {
  if (formattedAmount.isEmpty) return 0.0;

  // Binlik ayırıcıları kaldır (nokta)
  String cleaned = formattedAmount.replaceAll('.', '');

  // Ondalık ayırıcıyı noktaya çevir (virgül)
  cleaned = cleaned.replaceAll(',', '.');

  try {
    return double.parse(cleaned);
  } catch (e) {
    return 0.0;
  }
}

/// Double'ı formatlanmış string'e çevirir
/// Örnek: 1234.56 -> "1.234,56"
String formatAmountToString(double amount) {
  // 2 ondalık basamağa yuvarla
  String amountStr = amount.toStringAsFixed(2);

  // Nokta varsa ayır
  List<String> parts = amountStr.split('.');
  String integerPart = parts[0];
  String decimalPart = parts.length > 1 ? parts[1] : '00';

  // Tam kısmı binlik ayırıcı ile formatla
  String formatted = '';
  int count = 0;
  for (int i = integerPart.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) {
      formatted = '.$formatted';
    }
    formatted = integerPart[i] + formatted;
    count++;
  }

  return '$formatted,$decimalPart';
}

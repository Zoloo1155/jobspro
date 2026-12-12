import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _fmt = NumberFormat('#,##0', 'en_US');

/// 10000 -> "10,000₮" (never abbreviated).
String formatMoney(num v) => '${_fmt.format(v)}₮';

/// "10,000" -> 10000
int? parseMoney(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), ''));

/// Live thousands separator while typing: 10000 -> 10,000
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = _fmt.format(int.parse(digits));
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

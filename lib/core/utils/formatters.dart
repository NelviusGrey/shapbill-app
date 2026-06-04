import 'package:intl/intl.dart';

String currencySymbolFor(String currencyCode) {
  switch (currencyCode.toUpperCase()) {
    case 'NGN':
      return '\u20A6';
    case 'USD':
      return '\$';
    case 'EUR':
      return '\u20AC';
    case 'GBP':
      return '\u00A3';
    default:
      return currencyCode.toUpperCase();
  }
}

String formatCurrency(
  num amount, {
  String currencyCode = 'NGN',
  int decimalDigits = 0,
}) {
  final symbol = currencySymbolFor(currencyCode);
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: '$symbol ',
    decimalDigits: decimalDigits,
  ).format(amount);
}

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatMonth(DateTime date) => DateFormat('MMM').format(date);

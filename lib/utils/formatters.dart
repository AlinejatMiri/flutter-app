import 'package:intl/intl.dart';

/// Currency symbol used across the app. Change this one value to switch to a
/// different currency.
const String kCurrencySymbol = r'$';

final NumberFormat _money = NumberFormat.currency(
  locale: 'en_US',
  symbol: kCurrencySymbol,
  decimalDigits: 2,
);

final NumberFormat _wholeNumber = NumberFormat.decimalPattern('en_US');

/// Formats an amount as currency, e.g. `$1,250.00`.
String formatMoney(num value) => _money.format(value);

/// Formats a count with thousands separators, e.g. `1,250`.
String formatCount(num value) => _wholeNumber.format(value);

/// `1 unit` / `3 units`
String formatUnits(int count) => '$count ${count == 1 ? 'unit' : 'units'}';

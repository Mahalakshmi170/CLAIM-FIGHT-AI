import 'package:intl/intl.dart';

/// Indian market formatting utilities:
/// - Currency in Indian numbering system (`₹2,00,000`)
/// - Dates as `DD MMM YYYY` (`14 Mar 2026`)
abstract final class AppFormatters {
  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final DateFormat _indianDateFormat = DateFormat('dd MMM yyyy', 'en_US');

  static String currency(num amount) => _inrFormat.format(amount);

  static String date(DateTime date) => _indianDateFormat.format(date);

  static String dateRange(DateTime start, DateTime end) =>
      '${date(start)} – ${date(end)}';
}

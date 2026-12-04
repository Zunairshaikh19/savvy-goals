import 'package:intl/intl.dart';

abstract final class Fmt {
  static final _money = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  static final _moneyShort = NumberFormat.compactCurrency(symbol: r'$');
  static final _date = DateFormat('d MMM yyyy');
  static final _dayMonth = DateFormat('d MMM');

  static String money(double v) => _money.format(v);

  /// `$1.2K` style for tight spaces. Falls back to full format under 1,000.
  static String moneyCompact(double v) =>
      v < 1000 ? _money.format(v) : _moneyShort.format(v);

  static String date(DateTime d) => _date.format(d);
  static String dayMonth(DateTime d) => _dayMonth.format(d);
  static String percent(double ratio) =>
      '${(ratio * 100).clamp(0, 100).round()}%';
}

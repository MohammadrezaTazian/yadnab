class PersianDateHelper {
  PersianDateHelper._();

  static const List<int> _gregorianMonthDays = [
    0,
    31,
    59,
    90,
    120,
    151,
    181,
    212,
    243,
    273,
    304,
    334,
  ];

  static const String _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

  /// Converts a Gregorian date to a Persian (Jalali) date.
  /// Returns the result in yyyy/MM/dd format.
  static String format(DateTime? date) {
    if (date == null) return '—';

    final result = _toJalali(date.year, date.month, date.day);

    final formatted =
        '${result.$1.toString().padLeft(4, '0')}/'
        '${result.$2.toString().padLeft(2, '0')}/'
        '${result.$3.toString().padLeft(2, '0')}';

    return _toPersianDigits(formatted);
  }

  static (int, int, int) _toJalali(int gy, int gm, int gd) {
    final adjustedYear = gm > 2 ? gy + 1 : gy;

    var days =
        355666 +
        (365 * gy) +
        ((adjustedYear + 3) ~/ 4) -
        ((adjustedYear + 99) ~/ 100) +
        ((adjustedYear + 399) ~/ 400) +
        gd +
        _gregorianMonthDays[gm - 1];

    var jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;

    jy += 4 * (days ~/ 1461);
    days %= 1461;

    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }

    final jm = days < 186 ? 1 + (days ~/ 31) : 7 + ((days - 186) ~/ 30);

    final jd = 1 + (days < 186 ? days % 31 : (days - 186) % 30);

    return (jy, jm, jd);
  }

  static String _toPersianDigits(String value) {
    return value.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _persianDigits[int.parse(match.group(0)!)],
    );
  }
}

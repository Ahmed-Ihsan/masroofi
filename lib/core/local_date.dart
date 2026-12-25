/// A calendar day without a time or a time zone.
///
/// Backed by a UTC [DateTime], where every day has 24 hours, so daylight
/// saving changes cannot shift or shorten a day.
final class LocalDate implements Comparable<LocalDate> {
  /// Throws an [ArgumentError] when the day does not exist.
  LocalDate(int year, int month, int day)
    : _utc = DateTime.utc(year, month, day) {
    // DateTime rolls 30 February over to March instead of refusing it.
    if (_utc.year != year || _utc.month != month || _utc.day != day) {
      throw ArgumentError('No such day: $year-$month-$day');
    }
  }

  LocalDate._(this._utc);

  /// Reads `YYYY-MM-DD`. Throws a [FormatException] for anything else.
  factory LocalDate.parse(String iso) {
    final match = _isoPattern.firstMatch(iso);
    if (match == null) throw FormatException('Not a YYYY-MM-DD date', iso);
    try {
      return LocalDate(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
    } on ArgumentError {
      throw FormatException('No such day', iso);
    }
  }

  /// The calendar day shown by [local], in whatever zone it is expressed.
  factory LocalDate.fromDateTime(DateTime local) =>
      LocalDate(local.year, local.month, local.day);

  static final _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 is Monday and 7 is Sunday, as in [DateTime.weekday].
  int get weekday => _utc.weekday;

  int get daysInMonth => lastOfMonth.day;
  LocalDate get firstOfMonth => LocalDate(year, month, 1);

  /// Day 0 of the next month is the last day of this one.
  LocalDate get lastOfMonth => LocalDate._(DateTime.utc(year, month + 1, 0));

  LocalDate addDays(int days) =>
      LocalDate._(DateTime.utc(year, month, day + days));

  /// Negative when [other] is earlier.
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  bool isBefore(LocalDate other) => _utc.isBefore(other._utc);
  bool isAfter(LocalDate other) => _utc.isAfter(other._utc);

  String toIso() =>
      '${'$year'.padLeft(4, '0')}-${'$month'.padLeft(2, '0')}-'
      '${'$day'.padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is LocalDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => toIso();
}

/// A span of days that includes both [start] and [end].
final class DateRange {
  DateRange(this.start, this.end) {
    if (end.isBefore(start)) {
      throw ArgumentError('Range ends before it starts: $this');
    }
  }

  final LocalDate start;
  final LocalDate end;

  int get days => start.daysUntil(end) + 1;

  bool contains(LocalDate date) => !date.isBefore(start) && !date.isAfter(end);

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

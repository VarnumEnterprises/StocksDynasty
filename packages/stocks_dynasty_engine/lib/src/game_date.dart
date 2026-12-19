/// A calendar date in the game world.
///
/// The engine does its own civil-date arithmetic instead of relying on
/// platform calendar services, so a given step sequence lands on the
/// same dates on every platform and in every run. Determinism is a
/// design requirement: classroom comparison and later multiplayer
/// fairness both depend on identical results from identical inputs.
///
/// Port of `GameDate.swift`; the Swift source is the specification.
/// Swift's integer division truncates toward zero, and the Hinnant
/// algorithm below is written against that (note the explicit
/// negative-value adjustments). Dart's `~/` also truncates toward
/// zero, so the arithmetic transcribes literally — do not substitute
/// floor division or `DateTime` arithmetic.
library;

import 'json_codec.dart';

class GameDate implements Comparable<GameDate> {
  final int year;
  final int month;
  final int day;

  const GameDate({required this.year, required this.month, required this.day});

  factory GameDate.fromJson(Object? json) {
    final map = asObject(json, 'GameDate');
    return GameDate(
      year: asInt(map['year'], 'year'),
      month: asInt(map['month'], 'month'),
      day: asInt(map['day'], 'day'),
    );
  }

  Map<String, Object?> toJson() => {'day': day, 'month': month, 'year': year};

  @override
  int compareTo(GameDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(GameDate other) => compareTo(other) < 0;
  bool operator >(GameDate other) => compareTo(other) > 0;
  bool operator <=(GameDate other) => compareTo(other) <= 0;
  bool operator >=(GameDate other) => compareTo(other) >= 0;

  /// Serial day number, using the civil calendar algorithm published by
  /// Howard Hinnant. Day zero is 1970-01-01.
  int get serialDay {
    final adjustedYear = month <= 2 ? year - 1 : year;
    final era = (adjustedYear >= 0 ? adjustedYear : adjustedYear - 399) ~/ 400;
    final yearOfEra = adjustedYear - era * 400;
    final shiftedMonth = month > 2 ? month - 3 : month + 9;
    final dayOfYear = (153 * shiftedMonth + 2) ~/ 5 + day - 1;
    final dayOfEra =
        yearOfEra * 365 + yearOfEra ~/ 4 - yearOfEra ~/ 100 + dayOfYear;
    return era * 146097 + dayOfEra - 719468;
  }

  /// Builds a date from a serial day number produced by [serialDay].
  factory GameDate.fromSerialDay(int serialDay) {
    final shifted = serialDay + 719468;
    final era = (shifted >= 0 ? shifted : shifted - 146096) ~/ 146097;
    final dayOfEra = shifted - era * 146097;
    final yearOfEra =
        (dayOfEra - dayOfEra ~/ 1460 + dayOfEra ~/ 36524 - dayOfEra ~/ 146096) ~/
            365;
    final baseYear = yearOfEra + era * 400;
    final dayOfYear =
        dayOfEra - (365 * yearOfEra + yearOfEra ~/ 4 - yearOfEra ~/ 100);
    final monthPrime = (5 * dayOfYear + 2) ~/ 153;
    final resolvedDay = dayOfYear - (153 * monthPrime + 2) ~/ 5 + 1;
    final resolvedMonth = monthPrime < 10 ? monthPrime + 3 : monthPrime - 9;
    return GameDate(
      year: resolvedMonth <= 2 ? baseYear + 1 : baseYear,
      month: resolvedMonth,
      day: resolvedDay,
    );
  }

  /// Returns the date a given number of days after this date.
  GameDate addingDays(int days) => GameDate.fromSerialDay(serialDay + days);

  /// The last day of this date's month.
  GameDate get lastDayOfMonth =>
      GameDate(year: year, month: month, day: daysInMonth(year, month));

  /// True when this date is the last day of its month.
  bool get isLastDayOfMonth => day == daysInMonth(year, month);

  /// Returns the date a given number of months after this date. The day
  /// clamps to the last day of the target month.
  GameDate addingMonths(int months) {
    final total = (year * 12 + (month - 1)) + months;
    final newYear = total >= 0 ? total ~/ 12 : (total - 11) ~/ 12;
    final newMonth = total - newYear * 12 + 1;
    final monthDays = daysInMonth(newYear, newMonth);
    final clampedDay = day < monthDays ? day : monthDays;
    return GameDate(year: newYear, month: newMonth, day: clampedDay);
  }

  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        return isLeapYear(year) ? 29 : 28;
      default:
        return 30;
    }
  }

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  @override
  bool operator ==(Object other) =>
      other is GameDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// How far one clock step moves the game date.
///
/// Game speeds (Design Brief Decision 41): weekly steps are the
/// NORMAL speed and monthly steps are the FAST speed. Both are
/// first-class and the player may switch between them at any time
/// (Decision 5). Daily steps exist only inside event mode.
enum StepGranularity {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly');

  final String rawValue;
  const StepGranularity(this.rawValue);

  /// The normal game speed: weekly steps.
  static StepGranularity get normalSpeed => StepGranularity.weekly;

  /// The fast game speed: monthly steps.
  static StepGranularity get fastSpeed => StepGranularity.monthly;

  static StepGranularity fromJson(Object? json) {
    final raw = asString(json, 'StepGranularity');
    for (final value in StepGranularity.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown StepGranularity: $raw');
  }

  String toJson() => rawValue;
}

/// The deterministic game clock.
///
/// The player may switch between weekly and monthly steps at any time.
/// Major events pause the clock: the clock stops on the event date and
/// switches to daily steps until the player leaves event mode.
///
/// Weekly steps advance exactly seven days from the current date, so
/// week-end step dates keep a fixed weekday cadence for the whole
/// game. The month-end close in weekly play is the last week-end close
/// on or before the last day of the month, which is what the price
/// lookup already returns for a month-end date: one weekly price
/// series serves both speeds (Dataset ruling, Question 4).
class GameClock {
  GameDate _currentDate;
  StepGranularity _granularity;
  StepGranularity? _granularityBeforeEvent;
  int _stepIndex;

  GameDate get currentDate => _currentDate;
  StepGranularity get granularity => _granularity;
  StepGranularity? get granularityBeforeEvent => _granularityBeforeEvent;
  int get stepIndex => _stepIndex;

  bool get isInEventMode => _granularityBeforeEvent != null;

  GameClock({required GameDate startDate, required StepGranularity granularity})
      : _currentDate = startDate,
        _granularity = granularity,
        _granularityBeforeEvent = null,
        _stepIndex = 0;

  GameClock._restored(this._currentDate, this._granularity,
      this._granularityBeforeEvent, this._stepIndex);

  factory GameClock.fromJson(Object? json) {
    final map = asObject(json, 'GameClock');
    return GameClock._restored(
      GameDate.fromJson(map['currentDate']),
      StepGranularity.fromJson(map['granularity']),
      map['granularityBeforeEvent'] == null
          ? null
          : StepGranularity.fromJson(map['granularityBeforeEvent']),
      asInt(map['stepIndex'], 'stepIndex'),
    );
  }

  Map<String, Object?> toJson() => {
        'currentDate': _currentDate.toJson(),
        'granularity': _granularity.toJson(),
        if (_granularityBeforeEvent != null)
          'granularityBeforeEvent': _granularityBeforeEvent!.toJson(),
        'stepIndex': _stepIndex,
      };

  /// The date the next full step would reach, before any event pause.
  GameDate nextStepDate() {
    switch (_granularity) {
      case StepGranularity.daily:
        return _currentDate.addingDays(1);
      case StepGranularity.weekly:
        return _currentDate.addingDays(7);
      case StepGranularity.monthly:
        return _currentDate.addingMonths(1);
    }
  }

  /// Advances the clock by one step and returns the new date.
  GameDate advance() {
    _currentDate = nextStepDate();
    _stepIndex += 1;
    return _currentDate;
  }

  /// Advances in weekly steps to the last week-end step date that
  /// falls inside the current month, and returns the date reached.
  ///
  /// From a January 1 start the weekly cadence lands on January 8,
  /// 15, 22, and 29; the next step would land in February, so the
  /// month-end step date is January 29, and the month-end close is
  /// the price visible on that date. In monthly or daily mode this
  /// advances a single step instead. Deterministic: the cadence is
  /// pure date arithmetic from the current date.
  ///
  /// Standing note (Bug Sweep N-5, Dec 19, 2026): in the Dart
  /// tree this is driven by the golden replay and the clock tests
  /// (the golden cases name it as an operation); the app advances
  /// its clock through advance and the event road instead.
  GameDate advanceToMonthEnd() {
    if (_granularity != StepGranularity.weekly) return advance();
    final monthEnd = _currentDate.lastDayOfMonth;
    while (nextStepDate() <= monthEnd) {
      advance();
    }
    return _currentDate;
  }

  /// Moves the clock to an exact date, used when an event pauses play.
  void moveTo(GameDate date) {
    _currentDate = date;
    _stepIndex += 1;
  }

  /// Switches between weekly and monthly play. Switching is not allowed
  /// in the middle of an event; the event must end first.
  void setGranularity(StepGranularity newValue) {
    if (isInEventMode) return;
    _granularity = newValue;
  }

  /// Enters daily event mode, remembering the granularity to restore.
  void enterEventMode() {
    if (isInEventMode) return;
    _granularityBeforeEvent = _granularity;
    _granularity = StepGranularity.daily;
  }

  /// Leaves event mode and restores the remembered granularity.
  void exitEventMode() {
    final remembered = _granularityBeforeEvent;
    if (remembered == null) return;
    _granularity = remembered;
    _granularityBeforeEvent = null;
  }

  @override
  bool operator ==(Object other) =>
      other is GameClock &&
      other._currentDate == _currentDate &&
      other._granularity == _granularity &&
      other._granularityBeforeEvent == _granularityBeforeEvent &&
      other._stepIndex == _stepIndex;

  @override
  int get hashCode => Object.hash(
      _currentDate, _granularity, _granularityBeforeEvent, _stepIndex);
}

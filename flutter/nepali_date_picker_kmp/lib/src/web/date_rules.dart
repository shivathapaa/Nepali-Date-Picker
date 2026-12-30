// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import '../model/simple_types.dart';
import 'picker_params.dart';

/// The Bikram Sambat arithmetic a picker's bounds need.
abstract interface class BsCalendar {
  SimpleDate get today;

  int daysInMonth(int year, int month);

  /// 1 for Sunday through 7 for Saturday.
  int weekdayOf(SimpleDate date);

  /// The date [days] after [date], or null when that is not a supported date.
  SimpleDate? addDays(SimpleDate date, int days);
}

/// Which days a picker lets the user choose: every day from [min] to [max],
/// ends included, that [refuses] does not turn down.
class DateRules {
  const DateRules({this.min, this.max, this.refuses});

  /// Reads the selectable rule and the year range [params] carry. The rules
  /// compose, so a day has to pass every one that was set.
  factory DateRules.of(PickerParams params, BsCalendar calendar) {
    final years = params.yearRange;
    var min = years == null ? null : SimpleDate(years.first, 1, 1);
    var max = years == null
        ? null
        : SimpleDate(years.last, 12, calendar.daysInMonth(years.last, 12));

    final rule = params.group('selectable');
    if (rule == null) return DateRules(min: min, max: max);

    final after = rule.date('minDate');
    if (after != null) {
      final first = rule.flag('includeMinDate')
          ? after
          : calendar.addDays(after, 1);
      if (first == null) return const DateRules(refuses: _everyDay);
      if (min == null || first.compareTo(min) > 0) min = first;
    }
    final before = rule.date('maxDate');
    if (before != null) {
      final last = rule.flag('includeMaxDate')
          ? before
          : calendar.addDays(before, -1);
      if (last == null) return const DateRules(refuses: _everyDay);
      if (max == null || last.compareTo(max) < 0) max = last;
    }

    final weekdays = rule.integers('excludeWeekend').toSet();
    final closures = <SimpleDate>{
      for (final event in rule.events('policyEvents'))
        if (event.closesOffices) event.date,
    };
    return DateRules(
      min: min,
      max: max,
      refuses: weekdays.isEmpty && closures.isEmpty
          ? null
          : (date) =>
                closures.contains(date) ||
                (weekdays.isNotEmpty &&
                    weekdays.contains(calendar.weekdayOf(date))),
    );
  }

  /// Null leaves that end open.
  final SimpleDate? min;
  final SimpleDate? max;

  /// Turns single days down. Null when every day in between can be chosen.
  final bool Function(SimpleDate date)? refuses;

  /// [date], or the nearest day from [min] to [max].
  SimpleDate clamp(SimpleDate date) {
    final min = this.min;
    final max = this.max;
    if (min != null && date.compareTo(min) < 0) return min;
    if (max != null && date.compareTo(max) > 0) return max;
    return date;
  }

  static bool _everyDay(SimpleDate date) => true;
}

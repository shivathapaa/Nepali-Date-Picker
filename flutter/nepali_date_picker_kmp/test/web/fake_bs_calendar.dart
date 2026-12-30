// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:nepali_date_picker_kmp/src/model/simple_types.dart';
import 'package:nepali_date_picker_kmp/src/web/date_rules.dart';

/// A calendar simple enough to check by hand: every month has 30 days, the
/// years run from 2080 to 2090, and 2080-01-01 is a Sunday.
class FakeBsCalendar implements BsCalendar {
  static const int _days = 30;

  @override
  SimpleDate get today => const SimpleDate(2085, 6, 15);

  @override
  int daysInMonth(int year, int month) => _days;

  @override
  int weekdayOf(SimpleDate date) => _index(date) % 7 + 1;

  @override
  SimpleDate? addDays(SimpleDate date, int days) {
    final index = _index(date) + days;
    if (index < 0 || index >= 11 * 12 * _days) return null;
    return SimpleDate(
      2080 + index ~/ (12 * _days),
      index ~/ _days % 12 + 1,
      index % _days + 1,
    );
  }

  static int _index(SimpleDate date) =>
      ((date.year - 2080) * 12 + date.month - 1) * _days + date.dayOfMonth - 1;
}

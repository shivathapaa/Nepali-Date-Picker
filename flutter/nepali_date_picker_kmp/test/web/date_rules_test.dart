// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';
import 'package:nepali_date_picker_kmp/src/pickers/platform_picker_view.dart';
import 'package:nepali_date_picker_kmp/src/web/date_rules.dart';
import 'package:nepali_date_picker_kmp/src/web/picker_params.dart';

import 'fake_bs_calendar.dart';

DateRules rulesOf(NepaliSelectableDates? dates, {YearRange? years}) =>
    DateRules.of(
      PickerParams(
        buildPickerCreationParams(
          variant: 'datePicker',
          selectableDates: dates,
          yearRange: years,
        ),
      ),
      FakeBsCalendar(),
    );

void main() {
  const from = SimpleDate(2082, 6, 30);
  const to = SimpleDate(2083, 1, 1);

  test('without a rule every day can be chosen', () {
    final rules = rulesOf(null);

    expect(rules.min, isNull);
    expect(rules.max, isNull);
    expect(rules.refuses, isNull);
  });

  test('a bound that is not included moves to the day next to it', () {
    final open = rulesOf(NepaliSelectableDates.range(from, to));
    expect(open.min, const SimpleDate(2082, 7, 1));
    expect(open.max, const SimpleDate(2082, 12, 30));

    final closed = rulesOf(
      NepaliSelectableDates.range(
        from,
        to,
        includeMinDate: true,
        includeMaxDate: true,
      ),
    );
    expect(closed.min, from);
    expect(closed.max, to);
  });

  test('the year range and the bounds both have to hold', () {
    const years = YearRange(2081, 2082);
    final years2 = rulesOf(null, years: years);
    expect(years2.min, const SimpleDate(2081, 1, 1));
    expect(years2.max, const SimpleDate(2082, 12, 30));

    final both = rulesOf(
      NepaliSelectableDates.range(
        from,
        const SimpleDate(2085, 1, 1),
        includeMinDate: true,
      ),
      years: years,
    );
    expect(both.min, from);
    expect(both.max, const SimpleDate(2082, 12, 30));
  });

  test('a bound past the last supported day leaves nothing to choose', () {
    final rules = rulesOf(
      NepaliSelectableDates.after(const SimpleDate(2090, 12, 30)),
    );

    expect(rules.refuses!(const SimpleDate(2085, 1, 1)), isTrue);
    expect(rules.refuses!(const SimpleDate(2090, 12, 30)), isTrue);
  });

  test('weekdays and the days a policy closes are refused one by one', () {
    // 2080-01-01 is a Sunday, so the 7th is a Saturday.
    final rules = rulesOf(
      NepaliSelectableDates(
        excludeWeekend: const <int>{7},
        excludeClosuresOf: NepaliCalendarPolicy(
          weeklyOffDays: const <int>{1},
          events: const <NepaliEvent>[
            NepaliEvent(
              year: 2080,
              month: 1,
              dayOfMonth: 3,
              name: 'Closed',
              kind: NepaliEventKind.governmentPublic,
              closesOffices: true,
            ),
            NepaliEvent(
              year: 2080,
              month: 1,
              dayOfMonth: 4,
              name: 'Open',
              kind: NepaliEventKind.observance,
              closesOffices: false,
            ),
          ],
        ),
      ),
    );

    final refused = <int>[
      for (var day = 1; day <= 14; day += 1)
        if (rules.refuses!(SimpleDate(2080, 1, day))) day,
    ];
    // The policy's own weekly day off does not refuse a day, only its events.
    expect(refused, <int>[3, 7, 14]);
  });

  test('a date outside the bounds moves to the nearest one inside', () {
    final rules = rulesOf(
      NepaliSelectableDates.range(
        from,
        to,
        includeMinDate: true,
        includeMaxDate: true,
      ),
    );

    expect(rules.clamp(const SimpleDate(2081, 1, 1)), from);
    expect(rules.clamp(const SimpleDate(2084, 1, 1)), to);
    expect(
      rules.clamp(const SimpleDate(2082, 9, 9)),
      const SimpleDate(2082, 9, 9),
    );
  });
}

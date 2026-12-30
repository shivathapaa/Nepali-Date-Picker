// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';
import 'package:nepali_date_picker_kmp/src/pickers/platform_picker_view.dart';
import 'package:nepali_date_picker_kmp/src/web/element_spec.dart';
import 'package:nepali_date_picker_kmp/src/web/picker_params.dart';

import 'fake_bs_calendar.dart';

/// The parameters [picker] sends, decoded the way the view factory gets them.
PickerParams paramsOf(StatelessWidget picker) {
  final view =
      // ignore: invalid_use_of_protected_member
      picker.build(_NoContext()) as NepaliPlatformPickerView;
  const codec = StandardMessageCodec();
  return PickerParams(
    codec.decodeMessage(codec.encodeMessage(view.creationParams))
        as Map<Object?, Object?>,
  );
}

ElementSpec specOf(StatelessWidget picker) =>
    elementsFor(paramsOf(picker), FakeBsCalendar()).single;

class _NoContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _nepali = NepaliDateLocale(language: NepaliLanguage.nepali);

void main() {
  test('a date picker carries its options over', () {
    final spec = specOf(
      NepaliDatePicker(
        initialSelectedDate: const SimpleDate(2082, 6, 4),
        locale: _nepali,
        showTodayButton: false,
        showEnglishDate: true,
        showCalendarSystemToggle: true,
        showAdjacentMonthDays: true,
        initialCalendarSystem: CalendarSystem.gregorian,
        onDateSelected: (_) {},
      ),
    );

    expect(spec.tag, 'nepali-date-picker');
    expect(spec.width, ElementWidth.picker);
    expect(spec.refuses, isNull);
    expect(spec.properties, <String, Object>{
      'language': 'ne',
      'calendarSystem': 'ad',
      'min': '',
      'max': '',
      'value': '2082-06-04',
      'showSecondaryDate': true,
      'showCalendarToggle': true,
      'showAdjacentMonthDays': true,
      'hideTodayButton': true,
    });
  });

  test('an unconfigured one keeps the Today button and nothing else', () {
    final spec = specOf(NepaliDatePicker(onDateSelected: (_) {}));

    expect(spec.properties['value'], '');
    expect(spec.properties['language'], 'en');
    expect(spec.properties['calendarSystem'], 'bs');
    expect(spec.properties['hideTodayButton'], isFalse);
    expect(spec.properties['showSecondaryDate'], isFalse);
    expect(spec.properties, isNot(contains('events')));
    expect(spec.colors, isEmpty);
  });

  test('a range picker starts on its two dates', () {
    final spec = specOf(
      NepaliDateRangePicker(
        initialSelectedStartDate: const SimpleDate(2082, 6, 4),
        initialSelectedEndDate: const SimpleDate(2082, 6, 20),
        onRangeSelected: (_, _) {},
      ),
    );

    expect(spec.tag, 'nepali-date-range-picker');
    expect(spec.properties['start'], '2082-06-04');
    expect(spec.properties['end'], '2082-06-20');
  });

  test('bounds and refused days reach the element', () {
    final spec = specOf(
      NepaliDatePicker(
        yearRange: const YearRange(2082, 2083),
        selectableDates: const NepaliSelectableDates(
          minDate: SimpleDate(2082, 6, 4),
          excludeWeekend: <int>{7},
        ),
        onDateSelected: (_) {},
      ),
    );

    expect(spec.properties['min'], '2082-06-05');
    expect(spec.properties['max'], '2083-12-30');
    expect(spec.refuses, isNotNull);
  });

  test('a text field reads and writes the pattern it is given', () {
    final spec = specOf(
      NepaliDateField(
        initialValue: const SimpleDate(2082, 6, 4),
        dateFormat: DatePattern.ddDashMmDashYyyy,
        label: 'Born',
        placeholder: 'Day first',
        supportingText: 'As on your passport',
        isError: true,
        enabled: false,
        readOnly: true,
        onValueChanged: (_) {},
      ),
    );

    expect(spec.tag, 'nepali-date-field');
    expect(spec.width, ElementWidth.fill);
    expect(spec.properties, <String, Object>{
      'language': 'en',
      'calendarSystem': 'bs',
      'min': '',
      'max': '',
      'format': 'dd-mm-yyyy',
      'supportingText': 'As on your passport',
      'disabled': true,
      'readOnly': true,
      'value': '2082-06-04',
      'label': 'Born',
      'placeholder': 'Day first',
      'error': true,
    });
  });

  test('every date pattern has a name the elements know', () {
    final formats = <Object?>[
      for (final pattern in DatePattern.values)
        specOf(
          NepaliDateField(dateFormat: pattern, onValueChanged: (_) {}),
        ).properties['format'],
    ];

    expect(formats, <String>[
      for (final pattern in DatePattern.values) pattern.literal.toLowerCase(),
    ]);
  });

  test('a filled field gets a calendar behind it', () {
    final spec = specOf(
      NepaliDateField(
        outlined: false,
        label: 'Born',
        supportingText: 'As on your passport',
        showCalendarSystemToggle: true,
        onValueChanged: (_) {},
      ),
    );

    expect(spec.tag, 'nepali-date-picker-docked');
    expect(spec.width, ElementWidth.fill);
    expect(spec.properties['label'], 'Born');
    expect(spec.properties['supportingText'], 'As on your passport');
    expect(spec.properties['showCalendarToggle'], isTrue);
  });

  test('a range field is one element, or two calendars when it is filled', () {
    NepaliDateRangeField field({required bool outlined}) =>
        NepaliDateRangeField(
          outlined: outlined,
          initialStartValue: const SimpleDate(2082, 6, 4),
          initialEndValue: const SimpleDate(2082, 6, 20),
          endLabel: 'Until',
          supportingText: 'Both included',
          isEndError: true,
          onRangeChanged: (_, _) {},
        );

    final outlined = paramsOf(field(outlined: true));
    final pair = elementsFor(outlined, FakeBsCalendar()).single;
    expect(pair.tag, 'nepali-date-range-field');
    expect(pair.properties['start'], '2082-06-04');
    expect(pair.properties['end'], '2082-06-20');
    expect(pair.properties['endLabel'], 'Until');
    expect(pair.properties['startError'], isFalse);
    expect(pair.properties['endError'], isTrue);
    expect(pair.properties['supportingText'], 'Both included');
    expect(sharedTextOf(outlined), isNull);

    final filled = paramsOf(field(outlined: false));
    final [start, end] = elementsFor(filled, FakeBsCalendar());
    expect(
      <String>[start.tag, end.tag],
      <String>['nepali-date-picker-docked', 'nepali-date-picker-docked'],
    );
    expect(start.properties['value'], '2082-06-04');
    expect(start.properties['label'], 'Start date');
    expect(start.properties['error'], isFalse);
    expect(end.properties['value'], '2082-06-20');
    expect(end.properties['label'], 'Until');
    expect(end.properties['error'], isTrue);
    // One line for the pair rather than one under each.
    expect(start.properties['supportingText'], '');
    expect(end.properties['supportingText'], '');
    expect(sharedTextOf(filled), 'Both included');
  });

  test('a wheel is given the date it starts on', () {
    NepaliWheelDatePicker wheel({SimpleDate? date, YearRange? years}) =>
        NepaliWheelDatePicker(
          initialDate: date,
          yearRange: years,
          onDateChange: (_) {},
        );

    expect(specOf(wheel()).tag, 'nepali-wheel-date-picker');
    expect(specOf(wheel()).properties['value'], '2085-06-15');
    expect(
      specOf(wheel(date: const SimpleDate(2082, 6, 4))).properties['value'],
      '2082-06-04',
    );
    expect(
      specOf(wheel(years: const YearRange(2080, 2083))).properties['value'],
      '2083-12-30',
    );
  });

  group('the browsable calendar', () {
    test('shows what a wall calendar does unless told otherwise', () {
      final spec = specOf(const NepaliCalendar());

      expect(spec.tag, 'nepali-calendar');
      expect(spec.width, ElementWidth.calendar);
      expect(spec.properties['showAdjacentMonthDays'], isTrue);
      expect(spec.properties['showSecondaryDate'], isTrue);
      expect(spec.properties['showTodayButton'], isTrue);
      expect(spec.properties['showDaySummary'], isFalse);
      expect(spec.properties['showMonthEvents'], isFalse);
      // Nepal's office week, for a calendar given no events of its own.
      expect(spec.properties['weeklyOffDays'], '7');
    });

    test('can switch all of it off', () {
      final spec = specOf(
        const NepaliCalendar(
          showAdjacentMonthDays: false,
          showSecondaryDates: false,
          showTodayButton: false,
          events: NepaliPickerEventOptions(weeklyOffDays: <int>[]),
        ),
      );

      expect(spec.properties['showAdjacentMonthDays'], isFalse);
      expect(spec.properties['showSecondaryDate'], isFalse);
      expect(spec.properties['showTodayButton'], isFalse);
      expect(spec.properties['weeklyOffDays'], '');
    });

    test('keeps the names its lists are made of', () {
      final spec = specOf(
        const NepaliCalendar(
          events: NepaliPickerEventOptions(
            describeEvents: false,
            events: <NepaliPickerEvent>[
              NepaliPickerEvent(
                year: 2082,
                month: 6,
                dayOfMonth: 4,
                name: 'Fair',
                kind: NepaliEventKind.observance,
              ),
            ],
          ),
        ),
      );

      expect(
        (jsonDecode(spec.properties['events']! as String) as List<Object?>)
            .single,
        containsPair('name', 'Fair'),
      );
    });
  });

  group('events', () {
    const fair = NepaliPickerEvent(
      year: 2082,
      month: 6,
      dayOfMonth: 4,
      name: 'Fair',
      kind: NepaliEventKind.regional,
      closesOffices: true,
      color: Color(0x80112233),
      indicate: true,
      id: 'fair',
      payload: '{"stall":4}',
    );

    Map<String, Object> propertiesOf(NepaliPickerEventOptions events) => specOf(
      NepaliDatePicker(events: events, onDateSelected: (_) {}),
    ).properties;

    test('travel with everything they say about themselves', () {
      final properties = propertiesOf(
        const NepaliPickerEventOptions(
          weeklyOffDays: <int>[7, 1],
          events: <NepaliPickerEvent>[fair],
        ),
      );

      expect(properties['weeklyOffDays'], '7,1');
      expect(jsonDecode(properties['events']! as String), <Object?>[
        <String, Object?>{
          'date': '2082-06-04',
          'name': 'Fair',
          'kind': 'regional',
          'closesOffices': true,
          'indicate': true,
          'color': '#11223380',
          'id': 'fair',
          'payload': '{"stall":4}',
        },
      ]);
    });

    test('leave their names out when they are not to be announced', () {
      final properties = propertiesOf(
        const NepaliPickerEventOptions(
          events: <NepaliPickerEvent>[fair],
          describeEvents: false,
        ),
      );

      expect(properties['events'], isNot(contains('Fair')));
    });

    test('recolour only the slots that were set', () {
      final spec = specOf(
        NepaliDatePicker(
          events: const NepaliPickerEventOptions(
            publicHolidayColor: Color(0xFF00AA00),
          ),
          onDateSelected: (_) {},
        ),
      );

      expect(spec.colors, <String, String>{'--ndp-holiday-public': '#00aa00'});
    });

    test('take an ordinary day\'s colour when their marks are off', () {
      final spec = specOf(
        NepaliDatePicker(
          events: const NepaliPickerEventOptions(
            markWeeklyOff: false,
            markEvents: false,
            publicHolidayColor: Color(0xFF00AA00),
          ),
          onDateSelected: (_) {},
        ),
      );

      expect(spec.colors.keys, <String>[
        '--ndp-weekly-off',
        '--ndp-holiday-public',
        '--ndp-holiday-religious',
        '--ndp-holiday-regional',
        '--ndp-holiday-observance',
      ]);
      expect(spec.colors.values.toSet(), <String>{'var(--ndp-text)'});
    });

    test('name every kind the elements know', () {
      expect(eventKindNames, <String>[
        for (final kind in NepaliEventKind.values) kind.name,
      ]);
    });
  });
}

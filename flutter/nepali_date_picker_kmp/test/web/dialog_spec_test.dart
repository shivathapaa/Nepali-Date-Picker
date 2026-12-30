// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';
import 'package:nepali_date_picker_kmp/src/bridge.dart' as bridge;
import 'package:nepali_date_picker_kmp/src/validation.dart';
import 'package:nepali_date_picker_kmp/src/web/element_spec.dart';
import 'package:nepali_date_picker_kmp/src/web/picker_params.dart';

import '../recording_engine_api.dart';
import '../recording_host_api.dart';
import 'fake_bs_calendar.dart';

/// Pins what the dialog element is given for the configuration the public
/// functions send.
void main() {
  late RecordingHostApi host;

  setUp(() {
    bridge.engineApi = RecordingEngineApi();
    bridge.pickerHostApi = host = RecordingHostApi();
    NepaliDateValidation.debugResetCaches();
  });

  ElementSpec shown({bool fullscreen = false}) {
    final config = (fullscreen ? host.fullScreenDialogs : host.dialogs).single;
    return dialogElement(
      PickerParams.ofDialog(config),
      FakeBsCalendar(),
      confirmText: config.confirmText,
      dismissText: config.dismissText,
      title: config.title,
      fullscreen: fullscreen,
    );
  }

  test('an unconfigured dialog keeps the element\'s own heading', () async {
    await showNepaliDatePickerDialog(yearRange: const YearRange(2080, 2090));
    final spec = shown();

    expect(spec.tag, 'nepali-date-picker-dialog');
    expect(spec.properties, <String, Object>{
      'language': 'en',
      'calendarSystem': 'bs',
      'min': '2080-01-01',
      'max': '2090-12-30',
      'value': '',
      'heading': '',
      'confirmLabel': 'OK',
      'cancelLabel': 'Cancel',
      'fullscreen': false,
      'showSecondaryDate': false,
      'showCalendarToggle': false,
      'showAdjacentMonthDays': false,
      'hideTodayButton': false,
    });
  });

  test('a configured one carries every choice across', () async {
    await showNepaliDatePickerFullScreenDialog(
      initialSelectedDate: const SimpleDate(2082, 6, 4),
      locale: const NepaliDateLocale(language: NepaliLanguage.nepali),
      yearRange: const YearRange(2080, 2090),
      selectableDates: NepaliSelectableDates(
        minDate: const SimpleDate(2082, 6, 1),
        excludeClosuresOf: NepaliCalendarPolicy(
          events: const <NepaliEvent>[
            NepaliEvent(
              year: 2082,
              month: 6,
              dayOfMonth: 5,
              name: 'Closed',
              kind: NepaliEventKind.governmentPublic,
              closesOffices: true,
            ),
          ],
        ),
      ),
      showTodayButton: false,
      showEnglishDate: true,
      initialCalendarSystem: CalendarSystem.gregorian,
      showCalendarSystemToggle: true,
      showAdjacentMonthDays: true,
      events: const NepaliPickerEventOptions(
        weeklyOffDays: <int>[7, 1],
        events: <NepaliPickerEvent>[
          NepaliPickerEvent(
            year: 2082,
            month: 6,
            dayOfMonth: 4,
            name: 'Fair',
            kind: NepaliEventKind.observance,
            color: Color(0xFF112233),
          ),
        ],
        observanceColor: Color(0xFF445566),
      ),
      title: 'मिति',
      confirmText: 'ठिक छ',
      dismissText: 'रद्द',
    );
    final spec = shown(fullscreen: true);

    expect(spec.properties, containsPair('fullscreen', true));
    expect(spec.properties, containsPair('language', 'ne'));
    expect(spec.properties, containsPair('calendarSystem', 'ad'));
    expect(spec.properties, containsPair('value', '2082-06-04'));
    expect(spec.properties, containsPair('min', '2082-06-02'));
    expect(spec.properties, containsPair('heading', 'मिति'));
    expect(spec.properties, containsPair('confirmLabel', 'ठिक छ'));
    expect(spec.properties, containsPair('cancelLabel', 'रद्द'));
    expect(spec.properties, containsPair('showSecondaryDate', true));
    expect(spec.properties, containsPair('showCalendarToggle', true));
    expect(spec.properties, containsPair('showAdjacentMonthDays', true));
    expect(spec.properties, containsPair('hideTodayButton', true));
    expect(spec.properties, containsPair('weeklyOffDays', '7,1'));
    expect(jsonDecode(spec.properties['events']! as String), <Object?>[
      <String, Object?>{
        'date': '2082-06-04',
        'name': 'Fair',
        'kind': 'observance',
        'closesOffices': false,
        'indicate': false,
        'color': '#112233',
      },
    ]);
    expect(spec.colors, <String, String>{
      '--ndp-holiday-observance': '#445566',
    });
    expect(spec.refuses!(const SimpleDate(2082, 6, 5)), isTrue);
    expect(spec.refuses!(const SimpleDate(2082, 6, 6)), isFalse);
  });
}

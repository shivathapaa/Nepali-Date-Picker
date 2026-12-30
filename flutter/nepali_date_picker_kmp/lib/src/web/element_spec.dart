// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:convert';

import '../model/simple_types.dart';
import 'css_color.dart';
import 'date_rules.dart';
import 'picker_params.dart';

/// How wide an element grows inside the space its widget was given.
enum ElementWidth {
  /// All of it, as a text field does.
  fill('100%'),

  /// Up to the width of a Material date picker, centred.
  picker('min(100%, 360px)'),

  /// Up to a comfortable month, centred. The cells are square, so a wider one
  /// would also be taller than the page.
  calendar('min(100%, 560px)');

  const ElementWidth(this.css);

  final String css;
}

/// A picker element and how to configure it.
class ElementSpec {
  const ElementSpec(
    this.tag,
    this.properties, {
    this.width = ElementWidth.picker,
    this.refuses,
    this.colors = const <String, String>{},
  });

  final String tag;

  /// The element's properties by name, each a string or a boolean.
  final Map<String, Object> properties;

  final ElementWidth width;

  /// Turns single days down on top of the `min` and `max` properties.
  final bool Function(SimpleDate date)? refuses;

  /// Custom properties that recolour this element alone.
  final Map<String, String> colors;
}

/// The wire names of the date patterns, in declaration order.
const List<String> _patterns = <String>[
  'yyyy/mm/dd',
  'yyyy-mm-dd',
  'dd/mm/yyyy',
  'dd-mm-yyyy',
];

/// The element names of the event kinds, in declaration order.
const List<String> eventKindNames = <String>[
  'governmentPublic',
  'religious',
  'regional',
  'observance',
];

/// [date] as the elements write it, `YYYY-MM-DD`, or empty for none.
String isoOf(SimpleDate? date) {
  if (date == null) return '';
  String pad(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${pad(date.month)}-${pad(date.dayOfMonth)}';
}

/// The elements that show the picker [params] describes, in reading order.
///
/// Every variant is one element except the filled range field, whose two
/// dates each open a calendar of their own.
List<ElementSpec> elementsFor(PickerParams params, BsCalendar calendar) {
  final rules = DateRules.of(params, calendar);
  return switch (params.variant) {
    'docked' => <ElementSpec>[_docked(params, rules)],
    'wheel' => <ElementSpec>[_wheel(params, rules, calendar)],
    'rangePicker' => <ElementSpec>[
      _spec('nepali-date-range-picker', params, rules, <String, Object>{
        'start': isoOf(params.initialDate),
        'end': isoOf(params.initialEndDate),
        ..._picker(params),
      }),
    ],
    'dateField' => <ElementSpec>[
      params.flag('outlined', fallback: true)
          ? _field('nepali-date-field', params, rules, <String, Object>{
              'value': isoOf(params.initialDate),
              'label': params.text('label') ?? '',
              'placeholder': params.text('placeholder') ?? '',
              'error': params.flag('isError'),
            })
          : _docked(params, rules),
    ],
    'rangeField' =>
      params.flag('outlined', fallback: true)
          ? <ElementSpec>[
              _field('nepali-date-range-field', params, rules, <String, Object>{
                'start': isoOf(params.initialDate),
                'end': isoOf(params.initialEndDate),
                'startLabel': params.text('startLabel') ?? '',
                'endLabel': params.text('endLabel') ?? '',
                'startError': params.flag('isStartError'),
                'endError': params.flag('isEndError'),
              }),
            ]
          : <ElementSpec>[
              _dockedEnd(params, rules, isStart: true),
              _dockedEnd(params, rules, isStart: false),
            ],
    'calendar' => <ElementSpec>[_calendar(params)],
    _ => <ElementSpec>[
      _spec('nepali-date-picker', params, rules, <String, Object>{
        'value': isoOf(params.initialDate),
        ..._picker(params),
      }),
    ],
  };
}

/// The supporting text that goes under a picker of two elements as a whole, or
/// null for a picker that is one element and shows its own.
String? sharedTextOf(PickerParams params) =>
    params.variant == 'rangeField' && !params.flag('outlined', fallback: true)
    ? params.text('supportingText')
    : null;

/// The modal picker, with the rest of what it is given on top of [params].
ElementSpec dialogElement(
  PickerParams params,
  BsCalendar calendar, {
  required String confirmText,
  required String dismissText,
  String? title,
  bool fullscreen = false,
}) => _spec(
  'nepali-date-picker-dialog',
  params,
  DateRules.of(params, calendar),
  <String, Object>{
    'value': isoOf(params.initialDate),
    'heading': title ?? '',
    'confirmLabel': confirmText,
    'cancelLabel': dismissText,
    'fullscreen': fullscreen,
    ..._picker(params),
  },
);

/// What every element with a month grid reads beyond the shared properties.
Map<String, Object> _picker(PickerParams params) => <String, Object>{
  'showSecondaryDate': params.flag('showEnglishDate'),
  'showCalendarToggle': params.flag('showCalendarSystemToggle'),
  'showAdjacentMonthDays': params.flag('showAdjacentMonthDays'),
  'hideTodayButton': !params.flag('showTodayButton', fallback: true),
};

/// An element with a month grid, its bounds and the days it marks.
ElementSpec _spec(
  String tag,
  PickerParams params,
  DateRules rules,
  Map<String, Object> properties, {
  ElementWidth width = ElementWidth.picker,
}) {
  final events = params.group('events');
  return ElementSpec(
    tag,
    <String, Object>{
      'language': params.language,
      'calendarSystem': params.calendarSystem,
      'min': isoOf(rules.min),
      'max': isoOf(rules.max),
      if (events != null) ..._marks(events),
      ...properties,
    },
    width: width,
    refuses: rules.refuses,
    colors: events == null ? const <String, String>{} : _markColors(events),
  );
}

ElementSpec _field(
  String tag,
  PickerParams params,
  DateRules rules,
  Map<String, Object> properties,
) => ElementSpec(
  tag,
  <String, Object>{
    'language': params.language,
    'calendarSystem': params.calendarSystem,
    'min': isoOf(rules.min),
    'max': isoOf(rules.max),
    ..._typing(params),
    ...properties,
  },
  width: ElementWidth.fill,
  refuses: rules.refuses,
);

/// What every element with a text input reads. The docked picker sends none of
/// it and keeps the element's own defaults.
Map<String, Object> _typing(PickerParams params) => <String, Object>{
  'format': _patterns[params.integer('dateFormat', 0)],
  'supportingText': params.text('supportingText') ?? '',
  'disabled': !params.flag('enabled', fallback: true),
  'readOnly': params.flag('readOnly'),
};

ElementSpec _docked(PickerParams params, DateRules rules) =>
    _spec('nepali-date-picker-docked', params, rules, <String, Object>{
      'value': isoOf(params.initialDate),
      'label': params.text('label') ?? '',
      'placeholder': params.text('placeholder') ?? '',
      'error': params.flag('isError'),
      ..._typing(params),
      ..._picker(params),
    }, width: ElementWidth.fill);

ElementSpec _dockedEnd(
  PickerParams params,
  DateRules rules, {
  required bool isStart,
}) {
  final nepali = params.language == 'ne';
  return _spec('nepali-date-picker-docked', params, rules, <String, Object>{
    'value': isoOf(isStart ? params.initialDate : params.initialEndDate),
    'label': isStart
        ? params.text('startLabel') ?? (nepali ? 'सुरु मिति' : 'Start date')
        : params.text('endLabel') ?? (nepali ? 'अन्त्य मिति' : 'End date'),
    'error': params.flag(isStart ? 'isStartError' : 'isEndError'),
    ..._typing(params),
    ..._picker(params),
    // It belongs to the pair, see [sharedTextOf].
    'supportingText': '',
  }, width: ElementWidth.fill);
}

/// A wheel always holds a date, so it is given one: the initial date or today,
/// moved to the nearest day it offers.
ElementSpec _wheel(PickerParams params, DateRules rules, BsCalendar calendar) =>
    ElementSpec('nepali-wheel-date-picker', <String, Object>{
      'value': isoOf(rules.clamp(params.initialDate ?? calendar.today)),
      'language': params.language,
      'calendarSystem': params.calendarSystem,
      'min': isoOf(rules.min),
      'max': isoOf(rules.max),
      'showCalendarToggle': params.flag('showCalendarSystemToggle'),
    });

/// The browsable calendar, which has no bounds, and which keeps Nepal's office
/// week when it is given no events of its own.
ElementSpec _calendar(PickerParams params) {
  final events = params.group('events');
  return ElementSpec(
    'nepali-calendar',
    <String, Object>{
      'value': isoOf(params.initialDate),
      'language': params.language,
      'calendarSystem': params.calendarSystem,
      'showCalendarToggle': params.flag('showCalendarSystemToggle'),
      'showAdjacentMonthDays': params.flag(
        'showAdjacentMonthDays',
        fallback: true,
      ),
      'showSecondaryDate': params.flag('showSecondaryDates', fallback: true),
      'showTodayButton': params.flag('showTodayButton', fallback: true),
      'showDaySummary': params.flag('showDaySummary'),
      'showMonthEvents': params.flag('showMonthEvents'),
      if (events == null)
        'weeklyOffDays': '7'
      else
        // Its lists are the events' names, so they stay whatever is announced.
        ..._marks(events, named: true),
    },
    width: ElementWidth.calendar,
    colors: events == null ? const <String, String>{} : _markColors(events),
  );
}

Map<String, Object> _marks(PickerParams events, {bool named = false}) {
  final describe = named || events.flag('describeEvents', fallback: true);
  return <String, Object>{
    'weeklyOffDays': events.integers('weeklyOffDays').join(','),
    'events': jsonEncode(<Object>[
      for (final event in events.events('events'))
        <String, Object?>{
          'date': isoOf(event.date),
          if (describe) 'name': event.name,
          'kind': eventKindNames[event.kind],
          'closesOffices': event.closesOffices,
          'indicate': event.indicate,
          if (event.colorArgb != 0) 'color': cssColor(event.colorArgb),
          'id': ?event.id,
          'payload': ?event.payload,
        },
    ]),
  };
}

/// The colours the event options override. A mark that is switched off takes
/// the colour of an ordinary day.
Map<String, String> _markColors(PickerParams events) {
  const plain = 'var(--ndp-text)';
  final markEvents = events.flag('markEvents', fallback: true);
  final slots = <String, (bool, int)>{
    '--ndp-weekly-off': (
      events.flag('markWeeklyOff', fallback: true),
      events.integer('weeklyOffColorArgb', 0),
    ),
    '--ndp-holiday-public': (
      markEvents,
      events.integer('publicHolidayColorArgb', 0),
    ),
    '--ndp-holiday-religious': (
      markEvents,
      events.integer('religiousColorArgb', 0),
    ),
    '--ndp-holiday-regional': (
      markEvents,
      events.integer('regionalColorArgb', 0),
    ),
    '--ndp-holiday-observance': (
      markEvents,
      events.integer('observanceColorArgb', 0),
    ),
  };
  return <String, String>{
    for (final MapEntry(key: slot, value: (marked, argb)) in slots.entries)
      if (!marked) slot: plain else if (argb != 0) slot: cssColor(argb),
  };
}

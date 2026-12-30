// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import '../messages.g.dart';
import '../model/simple_types.dart';

/// What one picker was asked to show, read from the creation parameters
/// `buildPickerCreationParams` produces.
///
/// The Kotlin and Swift factories read the same keys, and an absent key means
/// the same default here as it does there. A number may arrive as an integer
/// or a double, depending on how the app was compiled.
class PickerParams {
  const PickerParams(this._entries);

  /// The parameters of a modal dialog, which travel as a typed message.
  factory PickerParams.ofDialog(DialogConfigDto config) {
    final selectable = config.selectable;
    final events = config.eventOptions;
    List<int>? date(DateDto? value) =>
        value == null ? null : <int>[value.year, value.month, value.dayOfMonth];

    return PickerParams(<String, Object?>{
      'initialDate': date(config.initialSelectedDate),
      'locale': <int>[config.locale.language.index],
      'yearRangeStart': config.yearRangeStart,
      'yearRangeEnd': config.yearRangeEnd,
      if (selectable != null)
        'selectable': <String, Object?>{
          'minDate': date(selectable.minDate),
          'maxDate': date(selectable.maxDate),
          'includeMinDate': selectable.includeMinDate,
          'includeMaxDate': selectable.includeMaxDate,
          'excludeWeekend': selectable.excludeWeekend,
          'policyEvents': <Object?>[
            for (final event
                in selectable.excludeClosuresOf?.events ?? const <EventDto>[])
              <Object?>[
                event.year,
                event.month,
                event.dayOfMonth,
                event.name,
                event.kind.index,
                event.closesOffices,
              ],
          ],
        },
      if (events != null)
        'events': <String, Object?>{
          'weeklyOffDays': events.weeklyOffDays,
          'events': <Object?>[
            for (final event in events.events)
              <Object?>[
                event.year,
                event.month,
                event.dayOfMonth,
                event.name,
                event.kind.index,
                event.closesOffices,
                event.colorArgb,
                event.indicate,
              ],
          ],
          'markWeeklyOff': events.markWeeklyOff,
          'markEvents': events.markEvents,
          'describeEvents': events.describeEvents,
          'weeklyOffColorArgb': events.weeklyOffColorArgb,
          'publicHolidayColorArgb': events.publicHolidayColorArgb,
          'religiousColorArgb': events.religiousColorArgb,
          'regionalColorArgb': events.regionalColorArgb,
          'observanceColorArgb': events.observanceColorArgb,
        },
      'showTodayButton': config.showTodayButton,
      'showEnglishDate': config.showEnglishDate,
      'initialCalendarSystemEra': config.initialCalendarSystemEra,
      'showCalendarSystemToggle': config.showCalendarSystemToggle,
      'showAdjacentMonthDays': config.showAdjacentMonthDays,
    });
  }

  final Map<Object?, Object?> _entries;

  String get variant => text('variant') ?? 'datePicker';

  SimpleDate? get initialDate => date('initialDate');
  SimpleDate? get initialEndDate => date('initialEndDate');

  /// The element language, `ne` or `en`.
  String get language {
    final locale = _entries['locale'] as List<Object?>?;
    final index = locale == null ? integer('language', 0) : _int(locale[0]);
    return index == 1 ? 'ne' : 'en';
  }

  /// The calendar on screen first, `ad` or `bs`.
  String get calendarSystem =>
      integer('initialCalendarSystemEra', 2) == 1 ? 'ad' : 'bs';

  YearRange? get yearRange {
    final first = _entries['yearRangeStart'] as num?;
    final last = _entries['yearRangeEnd'] as num?;
    return first == null || last == null
        ? null
        : YearRange(first.toInt(), last.toInt());
  }

  /// A nested group of parameters, or null when it was not sent.
  PickerParams? group(String key) {
    final entries = _entries[key] as Map<Object?, Object?>?;
    return entries == null ? null : PickerParams(entries);
  }

  bool flag(String key, {bool fallback = false}) =>
      _entries[key] as bool? ?? fallback;

  int integer(String key, int fallback) =>
      (_entries[key] as num?)?.toInt() ?? fallback;

  String? text(String key) => _entries[key] as String?;

  SimpleDate? date(String key) {
    final parts = _entries[key] as List<Object?>?;
    return parts == null ? null : _date(parts);
  }

  /// A list of whole numbers, empty when it was not sent.
  List<int> integers(String key) => <int>[
    for (final value in _entries[key] as List<Object?>? ?? const <Object?>[])
      _int(value),
  ];

  /// The events listed under [key], empty when none were sent.
  List<EventParams> events(String key) => <EventParams>[
    for (final row in _entries[key] as List<Object?>? ?? const <Object?>[])
      EventParams._(row! as List<Object?>),
  ];

  static int _int(Object? value) => (value! as num).toInt();

  static SimpleDate _date(List<Object?> parts) =>
      SimpleDate(_int(parts[0]), _int(parts[1]), _int(parts[2]));
}

/// One event row of the creation parameters.
class EventParams {
  EventParams._(List<Object?> row)
    : date = PickerParams._date(row),
      name = row[3]! as String,
      kind = PickerParams._int(row[4]),
      closesOffices = row[5]! as bool,
      colorArgb = row.length > 6 ? PickerParams._int(row[6]) : 0,
      indicate = row.length > 7 && row[7]! as bool,
      id = row.length > 8 ? row[8] as String? : null,
      payload = row.length > 9 ? row[9] as String? : null;

  final SimpleDate date;
  final String name;

  /// The index of the event's kind in declaration order.
  final int kind;

  final bool closesOffices;

  /// The event's own colour, or 0 to take the one its kind maps to.
  final int colorArgb;

  final bool indicate;
  final String? id;
  final String? payload;
}

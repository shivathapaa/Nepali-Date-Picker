// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// Converters between the pigeon wire types and the JavaScript engine's own
// strings and objects.

import 'dart:js_interop';

import '../messages.g.dart';
import 'element_spec.dart' show eventKindNames;
import 'picker_library.dart';

extension LangToJs on LangDto {
  String get js => this == LangDto.nepali ? 'ne' : 'en';
}

extension DateFormatStyleToJs on DateFormatStyleDto {
  String get js => switch (this) {
    DateFormatStyleDto.full => 'full',
    DateFormatStyleDto.long => 'long',
    DateFormatStyleDto.medium => 'medium',
    DateFormatStyleDto.shortMdy => 'short_mdy',
    DateFormatStyleDto.shortYmd => 'short_ymd',
    DateFormatStyleDto.compactMdy => 'compact_mdy',
    DateFormatStyleDto.compactYmd => 'compact_ymd',
  };
}

extension DatePatternToJs on DatePatternDto {
  String get js => switch (this) {
    DatePatternDto.yyyySlashMmSlashDd => 'yyyy/mm/dd',
    DatePatternDto.yyyyDashMmDashDd => 'yyyy-mm-dd',
    DatePatternDto.ddSlashMmSlashYyyy => 'dd/mm/yyyy',
    DatePatternDto.ddDashMmDashYyyy => 'dd-mm-yyyy',
  };
}

extension PolicyToJs on PolicyDto {
  JsPolicy toJs(PickerLibrary engine) => engine.createCalendarPolicy(
    <JSNumber>[for (final day in weeklyOffDays) day.toJS].toJS,
    <JsEvent>[for (final event in events) event.toJs(engine)].toJS,
  );
}

extension EventToJs on EventDto {
  JsEvent toJs(PickerLibrary engine) => engine.createDetailedEvent(
    year,
    month,
    dayOfMonth,
    name,
    kind.name,
    closesOffices,
    id,
    payload,
  );
}

extension YearRangeFromJs on JsYearRange {
  YearRangeDto toDto() => YearRangeDto(first: first, last: last);
}

extension CalendarFromJs on JsCalendar {
  CalendarDto toDto() => CalendarDto(
    year: year,
    month: month,
    dayOfMonth: dayOfMonth,
    era: era,
    firstDayOfMonth: firstDayOfMonth,
    lastDayOfMonth: lastDayOfMonth,
    totalDaysInMonth: totalDaysInMonth,
    dayOfWeekInMonth: dayOfWeekInMonth,
    dayOfWeek: dayOfWeek,
    dayOfYear: dayOfYear,
    weekOfMonth: weekOfMonth,
    weekOfYear: weekOfYear,
  );
}

extension MonthInfoFromJs on JsMonthInfo {
  MonthInfoDto toDto() => MonthInfoDto(
    year: year,
    month: month,
    totalDaysInMonth: totalDaysInMonth,
    firstDayOfMonth: firstDayOfMonth,
    lastDayOfMonth: lastDayOfMonth,
    daysFromStartOfWeekToFirstOfMonth: daysFromStartOfWeekToFirstOfMonth,
  );
}

extension TimeFromJs on JsTime {
  TimeDto toDto() => TimeDto(
    hour: hour,
    minute: minute,
    second: second,
    nanosecond: nanosecond,
  );
}

extension DateTimeFromJs on JsDateTime {
  DateTimeDto toDto() =>
      DateTimeDto(calendar: calendar.toDto(), time: time.toDto());
}

EventKindDto _kindOf(String name) =>
    EventKindDto.values[eventKindNames.indexOf(name)];

extension EventFromJs on JsEvent {
  EventDto toDto() => EventDto(
    year: year,
    month: month,
    dayOfMonth: dayOfMonth,
    name: name,
    kind: _kindOf(kind),
    closesOffices: closesOffices,
    id: id,
    payload: payload,
  );
}

extension EventsFromJs on JSArray<JsEvent> {
  List<EventDto> toDtos() => <EventDto>[
    for (final event in toDart) event.toDto(),
  ];
}

extension DayStatusFromJs on JsDayStatus {
  DayStatusDto toDto() => DayStatusDto(
    isWeeklyOff: isWeeklyOff,
    isNonWorking: isNonWorking,
    primaryKind: switch (primaryKind) {
      null => null,
      final kind => _kindOf(kind),
    },
    names: <String>[for (final name in names.toDart) name.toDart],
    events: events.toDtos(),
    closures: closures.toDtos(),
  );
}

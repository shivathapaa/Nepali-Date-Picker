// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:js_interop';

import 'package:flutter/services.dart';

import '../messages.g.dart';
import 'js_mapping.dart';
import 'picker_library.dart';

/// The conversion engine on the web: the same Kotlin code the native platforms
/// run, compiled to JavaScript and called in the page.
///
/// Failures surface as a [PlatformException] carrying the engine's message, as
/// they do on Android.
class WebEngineApi implements EngineApi {
  // The generated class names its channel fields this way.
  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';

  Future<T> _call<T>(T Function(PickerLibrary engine) body) async {
    final engine = await PickerLibrary.load();
    late final T result;
    final failure = engine.failureOf(
      () {
        result = body(engine);
      }.toJS,
    );
    if (failure != null) {
      throw PlatformException(code: 'NepaliDateEngine', message: failure);
    }
    return result;
  }

  @override
  Future<YearRangeDto> getBsYearRange() =>
      _call((engine) => engine.getBsYearRange().toDto());

  @override
  Future<YearRangeDto> getAdYearRange() =>
      _call((engine) => engine.getAdYearRange().toDto());

  @override
  Future<YearRangeDto> getAdYearRangeForBsYears(int first, int last) =>
      _call((engine) => engine.getAdYearRangeForBsYears(first, last).toDto());

  @override
  Future<CalendarDto> getTodayBs() =>
      _call((engine) => engine.getTodayBs().toDto());

  @override
  Future<CalendarDto> getTodayAd() =>
      _call((engine) => engine.getTodayAd().toDto());

  @override
  Future<TimeDto> getCurrentTime() =>
      _call((engine) => engine.getCurrentTime().toDto());

  @override
  Future<CalendarDto> convertAdToBs(int year, int month, int dayOfMonth) =>
      _call((engine) => engine.convertAdToBs(year, month, dayOfMonth).toDto());

  @override
  Future<CalendarDto> convertBsToAd(int year, int month, int dayOfMonth) =>
      _call((engine) => engine.convertBsToAd(year, month, dayOfMonth).toDto());

  @override
  Future<CalendarDto> getBsCalendar(int year, int month, int dayOfMonth) =>
      _call((engine) => engine.getBsCalendar(year, month, dayOfMonth).toDto());

  @override
  Future<CalendarDto> getAdCalendar(int year, int month, int dayOfMonth) =>
      _call((engine) => engine.getAdCalendar(year, month, dayOfMonth).toDto());

  @override
  Future<bool> isAdDateConvertible(int year, int month, int dayOfMonth) =>
      _call((engine) => engine.isAdDateConvertible(year, month, dayOfMonth));

  @override
  Future<MonthInfoDto> getBsMonth(int year, int month) =>
      _call((engine) => engine.getBsMonth(year, month).toDto());

  @override
  Future<MonthInfoDto> getAdMonth(int year, int month) =>
      _call((engine) => engine.getAdMonth(year, month).toDto());

  @override
  Future<List<CalendarDto?>> getBsCalendarsInAdMonth(int year, int month) =>
      _call(
        (engine) => <CalendarDto?>[
          for (final day in engine.getBsCalendarsInAdMonth(year, month).toDart)
            day?.toDto(),
        ],
      );

  @override
  Future<List<CalendarDto>> getAdCalendarsInBsMonth(int year, int month) =>
      _call(
        (engine) => <CalendarDto>[
          for (final day in engine.getAdCalendarsInBsMonth(year, month).toDart)
            day.toDto(),
        ],
      );

  @override
  Future<int> getTotalDaysInBsMonth(int year, int month) =>
      _call((engine) => engine.getTotalDaysInBsMonth(year, month));

  @override
  Future<int> getTotalDaysInAdMonth(int year, int month) =>
      _call((engine) => engine.getTotalDaysInAdMonth(year, month));

  @override
  Future<CalendarDto> addDaysToBsDate(
    int year,
    int month,
    int dayOfMonth,
    int days,
  ) => _call(
    (engine) => engine.addDaysToBsDate(year, month, dayOfMonth, days).toDto(),
  );

  @override
  Future<int> getBsDaysBetween(DateDto start, DateDto end) => _call(
    (engine) => engine.getBsDaysBetween(
      start.year,
      start.month,
      start.dayOfMonth,
      end.year,
      end.month,
      end.dayOfMonth,
    ),
  );

  @override
  Future<int> getAdDaysBetween(DateDto start, DateDto end) => _call(
    (engine) => engine.getAdDaysBetween(
      start.year,
      start.month,
      start.dayOfMonth,
      end.year,
      end.month,
      end.dayOfMonth,
    ),
  );

  @override
  Future<int> compareBsDates(DateDto from, DateDto to) => _call(
    (engine) => engine.compareBsDates(
      from.year,
      from.month,
      from.dayOfMonth,
      to.year,
      to.month,
      to.dayOfMonth,
    ),
  );

  @override
  Future<String> getWeekdayName(
    int dayOfWeek,
    NameFormatDto format,
    LangDto language,
  ) => _call(
    (engine) => engine.getWeekdayName(dayOfWeek, format.name, language.js),
  );

  @override
  Future<String> getBsMonthName(
    int month,
    NameFormatDto format,
    LangDto language,
  ) =>
      _call((engine) => engine.getBsMonthName(month, format.name, language.js));

  @override
  Future<String> getAdMonthName(
    int month,
    NameFormatDto format,
    LangDto language,
  ) =>
      _call((engine) => engine.getAdMonthName(month, format.name, language.js));

  @override
  Future<String> formatBsDate(CalendarDto calendar, LocaleDto locale) => _call(
    (engine) => engine.formatBsDate(
      calendar.year,
      calendar.month,
      calendar.dayOfMonth,
      calendar.dayOfWeek,
      locale.language.js,
      locale.dateFormat.js,
      locale.weekDayName.name,
      locale.monthName.name,
      locale.digitScript?.name,
    ),
  );

  @override
  Future<String> formatAdDate(CalendarDto calendar, LocaleDto locale) => _call(
    (engine) => engine.formatAdDate(
      calendar.year,
      calendar.month,
      calendar.dayOfMonth,
      calendar.dayOfWeek,
      locale.language.js,
      locale.dateFormat.js,
      locale.weekDayName.name,
      locale.monthName.name,
      locale.digitScript?.name,
    ),
  );

  @override
  Future<String> formatBsDateByPattern(
    String pattern,
    DateDto date,
    LangDto language,
  ) => _call(
    (engine) => engine.formatBsDateByPattern(
      pattern,
      date.year,
      date.month,
      date.dayOfMonth,
      language.js,
    ),
  );

  @override
  Future<String> formatAdDateByPattern(
    String pattern,
    DateDto date,
    LangDto language,
  ) => _call(
    (engine) => engine.formatAdDateByPattern(
      pattern,
      date.year,
      date.month,
      date.dayOfMonth,
      language.js,
    ),
  );

  @override
  Future<String> formatTimeByPattern(
    String pattern,
    TimeDto time,
    LangDto language,
  ) => _call(
    (engine) => engine.formatTimeByPattern(
      pattern,
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
      language.js,
    ),
  );

  @override
  Future<String> formatBsDateTimeByPattern(
    String pattern,
    DateDto date,
    TimeDto? time,
    LangDto language,
  ) => time == null
      ? formatBsDateByPattern(pattern, date, language)
      : _call(
          (engine) => engine.formatBsDateTimeByPattern(
            pattern,
            date.year,
            date.month,
            date.dayOfMonth,
            time.hour,
            time.minute,
            time.second,
            time.nanosecond,
            language.js,
          ),
        );

  @override
  Future<String> formatAdDateTimeByPattern(
    String pattern,
    DateDto date,
    TimeDto? time,
    LangDto language,
  ) => time == null
      ? formatAdDateByPattern(pattern, date, language)
      : _call(
          (engine) => engine.formatAdDateTimeByPattern(
            pattern,
            date.year,
            date.month,
            date.dayOfMonth,
            time.hour,
            time.minute,
            time.second,
            time.nanosecond,
            language.js,
          ),
        );

  @override
  Future<String> formatTimeEnglish(TimeDto time, bool use12HourFormat) => _call(
    (engine) => engine.formatTimeEnglish(
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
      use12HourFormat,
    ),
  );

  @override
  Future<String> formatTimeNepali(TimeDto time, bool use12HourFormat) => _call(
    (engine) => engine.formatTimeNepali(
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
      use12HourFormat,
    ),
  );

  @override
  Future<String> bsDateTimeToIso(DateDto date, TimeDto time) => _call(
    (engine) => engine.bsDateTimeToIso(
      date.year,
      date.month,
      date.dayOfMonth,
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
    ),
  );

  @override
  Future<String> adDateTimeToIso(DateDto date, TimeDto time) => _call(
    (engine) => engine.adDateTimeToIso(
      date.year,
      date.month,
      date.dayOfMonth,
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
    ),
  );

  @override
  Future<DateTimeDto> bsDateTimeFromIso(String isoDateTime) =>
      _call((engine) => engine.bsDateTimeFromIso(isoDateTime).toDto());

  @override
  Future<DateTimeDto> adDateTimeFromIso(String isoDateTime) =>
      _call((engine) => engine.adDateTimeFromIso(isoDateTime).toDto());

  @override
  Future<String> localizeDigits(String text, DigitScriptDto script) =>
      _call((engine) => engine.localizeDigits(text, script.name));

  @override
  Future<String> toLatinDigits(String text) =>
      _call((engine) => engine.toLatinDigits(text));

  @override
  Future<String> wireFormatDate(
    DateDto date,
    DatePatternDto pattern,
    DigitScriptDto script,
  ) => _call(
    (engine) => engine.formatBsDateText(
      date.year,
      date.month,
      date.dayOfMonth,
      pattern.js,
      script.name,
    ),
  );

  @override
  Future<DateDto?> wireParseDate(String input, DatePatternDto pattern) =>
      _call((engine) {
        final date = engine.parseBsDateText(input, pattern.js);
        return date == null
            ? null
            : DateDto(
                year: date.year,
                month: date.month,
                dayOfMonth: date.dayOfMonth,
              );
      });

  @override
  Future<String> wireFormatTime(TimeDto time) => _call(
    (engine) => engine.formatTimeOfDay(
      time.hour,
      time.minute,
      time.second,
      time.nanosecond,
    ),
  );

  @override
  Future<TimeDto?> wireParseTime(String input) =>
      _call((engine) => engine.parseTimeOfDay(input)?.toDto());

  @override
  Future<DayStatusDto> statusOf(PolicyDto policy, DateDto date) => _call(
    (engine) => policy
        .toJs(engine)
        .statusOf(date.year, date.month, date.dayOfMonth)
        .toDto(),
  );

  @override
  Future<List<DayStatusDto>> monthStatus(
    PolicyDto policy,
    int year,
    int month,
  ) => _call(
    (engine) => <DayStatusDto>[
      for (final day in policy.toJs(engine).monthStatus(year, month).toDart)
        day.toDto(),
    ],
  );

  @override
  Future<List<EventDto>> eventsOn(PolicyDto policy, DateDto date) => _call(
    (engine) => policy
        .toJs(engine)
        .eventsOn(date.year, date.month, date.dayOfMonth)
        .toDtos(),
  );

  @override
  Future<List<EventDto>> eventsIn(PolicyDto policy, int year, int month) =>
      _call((engine) => policy.toJs(engine).eventsIn(year, month).toDtos());

  @override
  Future<bool> isNonWorkingDay(PolicyDto policy, DateDto date) => _call(
    (engine) => policy
        .toJs(engine)
        .isNonWorkingDay(date.year, date.month, date.dayOfMonth),
  );

  @override
  Future<int> workingDaysBetween(
    PolicyDto policy,
    DateDto start,
    DateDto end,
  ) => _call(
    (engine) => policy
        .toJs(engine)
        .workingDaysBetween(
          start.year,
          start.month,
          start.dayOfMonth,
          end.year,
          end.month,
          end.dayOfMonth,
        ),
  );

  @override
  Future<CalendarDto> nextWorkingDay(PolicyDto policy, DateDto from) => _call(
    (engine) => policy
        .toJs(engine)
        .nextWorkingDay(from.year, from.month, from.dayOfMonth)
        .toDto(),
  );

  @override
  Future<CalendarDto> addWorkingDays(
    PolicyDto policy,
    DateDto from,
    int days,
  ) => _call(
    (engine) => policy
        .toJs(engine)
        .addWorkingDays(from.year, from.month, from.dayOfMonth, days)
        .toDto(),
  );

  @override
  Future<List<EventDto>> eventSpanningDays(EventDto event, int days) => _call(
    (engine) => engine.expandEventDays(event.toJs(engine), days).toDtos(),
  );

  @override
  Future<List<EventDto>> eventSpanningThrough(EventDto event, DateDto end) =>
      _call(
        (engine) => engine
            .expandEventThrough(
              event.toJs(engine),
              end.year,
              end.month,
              end.dayOfMonth,
            )
            .toDtos(),
      );
}

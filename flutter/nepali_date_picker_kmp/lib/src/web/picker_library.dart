// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

import '../model/simple_types.dart';
import 'date_rules.dart';

/// The JavaScript module the plugin ships as an asset: the conversion engine,
/// and the picker elements it registers as it loads.
extension type PickerLibrary._(JSObject _) implements JSObject {
  static const String _asset =
      'packages/nepali_date_picker_kmp/assets/nepali_date_picker.js';

  static Future<PickerLibrary>? _loading;

  /// The module, loaded on the first call and shared from then on. A load that
  /// failed is tried again the next time.
  static Future<PickerLibrary> load() => _loading ??= _import();

  static Future<PickerLibrary> _import() async {
    // Relative to the page: an import is otherwise resolved against whichever
    // script the compiler placed it in.
    final url = Uri.parse(
      web.document.baseURI,
    ).resolve(ui_web.assetManager.getAssetUrl(_asset)).toString();
    try {
      return PickerLibrary._(await importModule(url.toJS).toDart);
    } catch (error) {
      _loading = null;
      throw StateError(
        'nepali_date_picker_kmp could not load $url, which holds its pickers '
        'and its conversion engine on the web: $error',
      );
    }
  }

  /// Runs [call] and returns the message of what it threw, or null when it
  /// finished.
  external String? failureOf(JSFunction call);

  external JsYearRange getBsYearRange();
  external JsYearRange getAdYearRange();
  external JsYearRange getAdYearRangeForBsYears(int first, int last);
  external JsCalendar getTodayBs();
  external JsCalendar getTodayAd();
  external JsTime getCurrentTime();

  external JsCalendar convertAdToBs(int year, int month, int day);
  external JsCalendar convertBsToAd(int year, int month, int day);
  external JsCalendar getBsCalendar(int year, int month, int day);
  external JsCalendar getAdCalendar(int year, int month, int day);
  external bool isAdDateConvertible(int year, int month, int day);

  external JsMonthInfo getBsMonth(int year, int month);
  external JsMonthInfo getAdMonth(int year, int month);
  external JSArray<JsCalendar?> getBsCalendarsInAdMonth(int year, int month);
  external JSArray<JsCalendar> getAdCalendarsInBsMonth(int year, int month);
  external int getTotalDaysInBsMonth(int year, int month);
  external int getTotalDaysInAdMonth(int year, int month);

  external JsCalendar addDaysToBsDate(int year, int month, int day, int days);
  external int getBsDaysBetween(
    int startYear,
    int startMonth,
    int startDay,
    int endYear,
    int endMonth,
    int endDay,
  );
  external int getAdDaysBetween(
    int startYear,
    int startMonth,
    int startDay,
    int endYear,
    int endMonth,
    int endDay,
  );
  external int compareBsDates(
    int fromYear,
    int fromMonth,
    int fromDay,
    int toYear,
    int toMonth,
    int toDay,
  );

  external String getWeekdayName(int day, String format, String language);
  external String getBsMonthName(int month, String format, String language);
  external String getAdMonthName(int month, String format, String language);

  external String formatBsDate(
    int year,
    int month,
    int day,
    int weekday,
    String language,
    String dateFormat,
    String weekdayName,
    String monthName,
    String? digitScript,
  );
  external String formatAdDate(
    int year,
    int month,
    int day,
    int weekday,
    String language,
    String dateFormat,
    String weekdayName,
    String monthName,
    String? digitScript,
  );
  external String formatBsDateByPattern(
    String pattern,
    int year,
    int month,
    int day,
    String language,
  );
  external String formatAdDateByPattern(
    String pattern,
    int year,
    int month,
    int day,
    String language,
  );
  external String formatTimeByPattern(
    String pattern,
    int hour,
    int minute,
    int second,
    int nanosecond,
    String language,
  );
  external String formatBsDateTimeByPattern(
    String pattern,
    int year,
    int month,
    int day,
    int hour,
    int minute,
    int second,
    int nanosecond,
    String language,
  );
  external String formatAdDateTimeByPattern(
    String pattern,
    int year,
    int month,
    int day,
    int hour,
    int minute,
    int second,
    int nanosecond,
    String language,
  );
  external String formatTimeEnglish(
    int hour,
    int minute,
    int second,
    int nanosecond,
    bool use12HourFormat,
  );
  external String formatTimeNepali(
    int hour,
    int minute,
    int second,
    int nanosecond,
    bool use12HourFormat,
  );

  external String bsDateTimeToIso(
    int year,
    int month,
    int day,
    int hour,
    int minute,
    int second,
    int nanosecond,
  );
  external String adDateTimeToIso(
    int year,
    int month,
    int day,
    int hour,
    int minute,
    int second,
    int nanosecond,
  );
  external JsDateTime bsDateTimeFromIso(String text);
  external JsDateTime adDateTimeFromIso(String text);

  external String localizeDigits(String text, String script);
  external String toLatinDigits(String text);

  external String formatBsDateText(
    int year,
    int month,
    int day,
    String pattern,
    String? digitScript,
  );
  external JsDate? parseBsDateText(String text, String pattern);
  external String formatTimeOfDay(
    int hour,
    int minute,
    int second,
    int nanosecond,
  );
  external JsTime? parseTimeOfDay(String text);

  external JsEvent createDetailedEvent(
    int year,
    int month,
    int day,
    String name,
    String kind,
    bool closesOffices,
    String? id,
    String? payload,
  );
  external JSArray<JsEvent> expandEventDays(JsEvent event, int days);
  external JSArray<JsEvent> expandEventThrough(
    JsEvent event,
    int endYear,
    int endMonth,
    int endDay,
  );
  external JsPolicy createCalendarPolicy(
    JSArray<JSNumber> weeklyOffDays,
    JSArray<JsEvent> events,
  );
}

/// A year, month and day in either calendar.
extension type JsDate._(JSObject _) implements JSObject {
  external int get year;
  external int get month;
  external int get dayOfMonth;
}

/// A fully described date, the engine's `CustomCalendar`.
extension type JsCalendar._(JSObject _) implements JsDate {
  external int get era;
  external int get firstDayOfMonth;
  external int get lastDayOfMonth;
  external int get totalDaysInMonth;
  external int get dayOfWeekInMonth;
  external int get dayOfWeek;
  external int get dayOfYear;
  external int get weekOfMonth;
  external int get weekOfYear;
}

extension type JsMonthInfo._(JSObject _) implements JSObject {
  external int get year;
  external int get month;
  external int get totalDaysInMonth;
  external int get firstDayOfMonth;
  external int get lastDayOfMonth;
  external int get daysFromStartOfWeekToFirstOfMonth;
}

extension type JsTime._(JSObject _) implements JSObject {
  external int get hour;
  external int get minute;
  external int get second;
  external int get nanosecond;
}

extension type JsDateTime._(JSObject _) implements JSObject {
  external JsCalendar get calendar;
  external JsTime get time;
}

extension type JsYearRange._(JSObject _) implements JSObject {
  external int get first;
  external int get last;
}

extension type JsEvent._(JSObject _) implements JsDate {
  external String get name;
  external String get kind;
  external bool get closesOffices;
  external String? get id;
  external String? get payload;
}

extension type JsDayStatus._(JSObject _) implements JSObject {
  external bool get isWeeklyOff;
  external bool get isNonWorking;
  external String? get primaryKind;
  external JSArray<JSString> get names;
  external JSArray<JsEvent> get events;
  external JSArray<JsEvent> get closures;
}

extension type JsPolicy._(JSObject _) implements JSObject {
  external JsDayStatus statusOf(int year, int month, int day);
  external JSArray<JsDayStatus> monthStatus(int year, int month);
  external JSArray<JsEvent> eventsOn(int year, int month, int day);
  external JSArray<JsEvent> eventsIn(int year, int month);
  external bool isNonWorkingDay(int year, int month, int day);
  external int workingDaysBetween(
    int startYear,
    int startMonth,
    int startDay,
    int endYear,
    int endMonth,
    int endDay,
  );
  external JsCalendar nextWorkingDay(int year, int month, int day);
  external JsCalendar addWorkingDays(int year, int month, int day, int days);
}

/// The engine's calendar, for reading a picker's bounds.
class EngineCalendar implements BsCalendar {
  const EngineCalendar(this._engine);

  final PickerLibrary _engine;

  @override
  SimpleDate get today => simpleDate(_engine.getTodayBs());

  @override
  int daysInMonth(int year, int month) =>
      _engine.getTotalDaysInBsMonth(year, month);

  @override
  int weekdayOf(SimpleDate date) {
    final first = _engine.getBsMonth(date.year, date.month).firstDayOfMonth;
    return (first - 1 + date.dayOfMonth - 1) % DateTime.daysPerWeek + 1;
  }

  @override
  SimpleDate? addDays(SimpleDate date, int days) {
    try {
      return simpleDate(
        _engine.addDaysToBsDate(date.year, date.month, date.dayOfMonth, days),
      );
    } catch (_) {
      return null;
    }
  }
}

SimpleDate simpleDate(JsDate date) =>
    SimpleDate(date.year, date.month, date.dayOfMonth);

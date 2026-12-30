# nepali_date_picker_kmp

Nepali (Bikram Sambat) date picker and BS/AD conversion engine for Flutter, bridging the compiled
[Nepali-Date-Picker](https://github.com/shivathapaa/Nepali-Date-Picker) Kotlin Multiplatform
library. The exact same engine ships to Maven Central, Swift Package Manager and npm
(`@nepali-date-picker/core`), so every platform agrees on every date.

- Conversion engine: BS/AD both ways, month grids, arithmetic, comparisons, ISO 8601,
  locale and Unicode-pattern formatting, Devanagari digits, events, working-day math.
- Material3 pickers: calendar, docked, wheel, range, date fields and a full-screen or modal dialog.
  Android and iOS render them with the native Compose implementation, the web with the library's own
  web components.
- Android, iOS and the web, JavaScript and WebAssembly builds alike. For desktop use the same engine
  from Maven.

## Install

```yaml
dependencies:
  nepali_date_picker_kmp: ^3.5.0
```

Android needs `compileSdk 37.1`, `minSdk 24` or later and the Kotlin Gradle plugin 2.4 or newer.
Set the platform in `android/app/build.gradle.kts` with
`compileSdk { version = release(37) { minorApiLevel = 1 } }`. iOS needs iOS 15, Swift Package Manager
enabled (the default since Flutter 3.44; there is no CocoaPods support) and two host-app settings
the Compose runtime requires:

- `Info.plist`: `CADisableMinimumFrameDurationOnPhone` set to `YES` (Flutter's template already
  sets it).
- Build settings: `EXCLUDED_ARCHS[sdk=iphonesimulator*] = x86_64` (the Kotlin framework ships no
  Intel simulator slice).

The web needs nothing beyond the package. See [On the web](#on-the-web) for what differs there.

## The engine

Every call crosses a platform channel, or on the web waits for the engine to load, so everything
returns a `Future`; the work itself is a synchronous table lookup. Months and weekdays are 1 based: month 1 is
Baisakh or January, weekday 1 is Sunday through 7 for Saturday. `era` is 1 for AD, 2 for BS.

```dart
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

final today = await NepaliDateConverter.todayBs();
final bs = await NepaliDateConverter.convertAdToBs(2026, 9, 20);
final ad = await NepaliDateConverter.convertBsToAd(2083, 6, 4);

final month = await NepaliDateConverter.bsMonth(2083, 6);
final grid = await NepaliDateConverter.adCalendarsInBsMonth(2083, 6);

final label = await NepaliDateConverter.formatBsDate(
  bs,
  locale: const NepaliDateLocale(
    language: NepaliLanguage.nepali,
    dateFormat: NepaliDateFormatStyle.full,
  ),
);
final pattern = await NepaliDateConverter.formatBsDateByPattern(
  'yyyy MMMM d, EEEE',
  const SimpleDate(2083, 6, 4),
);
final devanagari = await NepaliDateConverter.localizeDigits('2083-06-04');
```

Inputs are validated on the Dart side against the supported ranges (BS 1970..2100,
AD 1913..2043) and the real month lengths; out of range input throws an `ArgumentError` without
crossing the bridge, identically on every platform.

### Events and working days

The library ships no holiday data. Hand your own events to a policy and ask it about days,
exactly like the npm package's `createCalendarPolicy`:

```dart
final policy = NepaliCalendarPolicy(
  weeklyOffDays: {7},
  events: [
    const NepaliEvent(
      year: 2083, month: 6, dayOfMonth: 17,
      name: 'Vijaya Dashami', kind: NepaliEventKind.governmentPublic,
    ),
  ],
);

final status = await policy.statusOf(const SimpleDate(2083, 6, 17));
final closedDays = await policy.monthStatus(2083, 6);
final workingDays = await policy.workingDaysBetween(
  const SimpleDate(2083, 6, 1),
  const SimpleDate(2083, 7, 1),
);
final deadline = await policy.addWorkingDays(const SimpleDate(2083, 6, 4), 10);
```

`NepaliDateFormatter` and `NepaliTimeFormatter` mirror the fixed-shape wire formatters used by
text fields, with `YYYY-MM-DD` in Latin digits as the canonical form.

## The pickers

The pickers are the library's real Compose Material3 UI, embedded as platform views, and on the web
its web components. Each widget sizes itself to the height the picker reports, so it drops into any
layout, and the two dialogs present natively with no platform view at all:

```dart
NepaliDatePicker(onDateSelected: (date) => print(date));
NepaliDateRangePicker(onRangeSelected: (start, end) {});
NepaliWheelDatePicker(onDateChange: (date) {});
NepaliDatePickerDocked(label: 'Date of birth', onDateSelected: (date) {});
NepaliDateField(label: 'Appointment', onValueChanged: (date) {});
NepaliDateRangeField(onRangeChanged: (start, end) {});
NepaliCalendarSystemToggle(onCalendarSystemChanged: (system) {});

final picked = await showNepaliDatePickerDialog();
final fullScreen = await showNepaliDatePickerFullScreenDialog(title: 'Select a date');
```

Selection rules cross the bridge as data through `NepaliSelectableDates` (before, after, range,
weekend and closure exclusion); event marks and colours through `NepaliPickerEventOptions`.

### The calendar

`NepaliCalendar` is the browsable month calendar rather than a picker: it fills the width it is
given, reads like a wall patro with both calendars' numbers per cell, and marks the days the
institution named in `events` is closed for.

```dart
NepaliCalendar(
  events: NepaliPickerEventOptions(events: marks),
  showDaySummary: true,
  showMonthEvents: true,
  onDaySelected: (date) => print(date),
  onEventTapped: (event) => print(event.id),
);
```

The day's summary and the month's list are drawn natively inside the same platform view, so all
three share one selection. Leave both off to render those lists in Dart instead, from
`NepaliCalendarPolicy.monthStatus` and `NepaliCalendarPolicy.eventsIn`.

An event's `id` and `payload` cross the bridge untouched and come back with `onEventTapped`, which
is how an app finds the record behind a line. Images belong there: keep the URL in the payload and
draw it yourself with `Image.network` or your image package of choice. Nothing in this plugin
fetches an image.

```dart
NepaliCalendar(
  events: NepaliPickerEventOptions(events: [
    NepaliPickerEvent(
      year: 2083, month: 6, dayOfMonth: 17,
      name: 'Indra Jatra', kind: NepaliEventKind.religious,
      id: 'indra-jatra',
      payload: '{"imageUrl":"https://example.org/jatra.jpg"}',
    ),
  ]),
  showMonthEvents: true,
  onEventTapped: (event) {
    final record = jsonDecode(event.payload!) as Map<String, Object?>;
    showBanner(record['imageUrl']! as String);
  },
);
```

### Theming

`NepaliPickerAppearance` drives the pickers' colours on every platform: assign slots, call
`apply()`, and every picker on screen repaints. A null slot keeps Material's own value.

```dart
NepaliPickerAppearance.brightness = NepaliPickerBrightness.dark;
NepaliPickerAppearance.primary = const Color(0xFFB1D18A);
await NepaliPickerAppearance.apply();
```

## On the web

`flutter run -d chrome` and `flutter build web`, with or without `--wasm`, work once the package is
added. The pickers and the engine arrive in one JavaScript file of 85 kB gzipped, which your app
serves with its other assets and loads with the first picker or engine call. They fetch nothing from
another site, and an Android or iOS build does not contain the file.

The widgets, functions and callbacks are the same. What some options do is not:

| Option | On the web |
| --- | --- |
| `showModeToggle` | No typed-input mode inside a calendar. `NepaliDateField` and `NepaliDatePickerDocked` take typed dates. |
| `showMonthsVertically`, `showYearPickerAndMonthNavigation` | One month at a time, with arrows and a list of years. |
| `outlined: false` on a field | Opens a calendar from the field, which picks at once and has no confirm or dismiss button. A range field opens one for each date. |
| `yearRange` | Days outside it cannot be chosen, though a calendar still shows them. `NepaliCalendar` browses every supported year. |
| `itemHeight`, `visibleItemCount` | Five rows of a fixed height. |
| `selectableDates` on the wheel | Its two bounds hold to the day. Weekends and closures cannot be left out of a wheel. |
| `locale`, `englishDateLocale`, `secondaryDateLocale` | The language of `locale` applies, with its own digits and full names. |
| `dateFormatStyle` | The docked picker shows its date the way it is typed. |
| `tintContainer`, `indicateWeeklyOff`, `markedContainerColor`, `tonalElevation` | Not drawn. |
| `NepaliPickerAppearance` | `primary`, `onPrimary`, `secondaryContainer`, `surface`, `onSurface`, `onSurfaceVariant` and `outline` apply. |

A calendar is up to 360 pixels wide and centred, `NepaliCalendar` up to 560, and the text fields fill
the width they are given.

A picker is an element of the page, as every platform view is on the web. Flutter content that opens
over one, such as a menu, needs
[`pointer_interceptor`](https://pub.dev/packages/pointer_interceptor) to receive its own clicks. The
two dialogs need nothing: they open above the whole Flutter view and keep it inert until they close.

## Limitations

- Everything is a `Future`; there is no synchronous API over a platform channel.
- Android, iOS and the web only. Desktop users take the same engine from Maven Central.
- On Android and iOS the picker widgets bring the Compose runtime into the app and run inside
  platform views; the text-field variants take input on the native side, so the software keyboard
  targets the platform view rather than a Flutter text input.
- Custom selectable-date predicates cannot cross the bridge; the shipped rules cover before,
  after, range, weekends and policy closures.
- Event data crosses as plain lists per call, never as a Dart callback into the engine.
- Pathological inputs that only fail deep inside the engine (a policy that never opens, an event
  span past the table's end) surface as errors on Android but can terminate an iOS app. The
  Dart-side validation makes this unreachable for date-shaped input. On the web they are errors.

The packaged `example/` is a compact single-file demo. The full multi-page showcase lives in the
[repository](https://github.com/shivathapaa/Nepali-Date-Picker) at `sample/flutterApp`.

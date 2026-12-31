# Nepali Date Picker for Flutter

<p align="center">
  <img src=".github/assets/banner-flutter.png" alt="The Nepali date picker in a Flutter app on a phone and in a browser" width="100%">
</p>

Nepali (Bikram Sambat) date pickers and BS/AD date conversion for Flutter, on Android, iOS and the
web, from one package:
[`nepali_date_picker_kmp`](https://pub.dev/packages/nepali_date_picker_kmp).

<p align="center">
  <a href="https://pub.dev/packages/nepali_date_picker_kmp"><img alt="pub.dev" src="https://img.shields.io/pub/v/nepali_date_picker_kmp?label=pub.dev&logo=dart&labelColor=E2E3D8&color=0175C2"></a>&nbsp;
  <a href="https://shivathapaa.github.io/Nepali-Date-Picker/flutter/"><img alt="Live demo" src="https://img.shields.io/badge/Live%20demo-%E2%86%92-4C662B?labelColor=E2E3D8"></a>&nbsp;
  <a href="https://github.com/shivathapaa/Nepali-Date-Picker/releases/latest/download/nepali-date-picker-flutter-sample.apk"><img alt="Download the Android demo app" src="https://img.shields.io/badge/download-Android%20demo-0175C2?logo=flutter&labelColor=E2E3D8"></a>&nbsp;
  <a href="https://pub.dev/documentation/nepali_date_picker_kmp/latest/"><img alt="API reference" src="https://img.shields.io/badge/API%20reference-%E2%86%92-12100E?labelColor=E2E3D8"></a>
</p>

**[Open the live demo](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/)** to try everything
below in your browser.

<details>
  <summary><b>Contents</b></summary>

* [Install](#install)
* [Your first picker](#your-first-picker)
* [The pickers](#the-pickers)
  * [Calendar](#calendar)
  * [Range](#range)
  * [Wheel](#wheel)
  * [Dropdown field](#dropdown-field)
  * [Dialogs](#dialogs)
  * [Typed fields](#typed-fields)
  * [Month calendar](#month-calendar)
* [Options every picker shares](#options-every-picker-shares)
* [Language and date format](#language-and-date-format)
* [Limiting which dates can be picked](#limiting-which-dates-can-be-picked)
* [Events and holidays](#events-and-holidays)
* [Colours and dark mode](#colours-and-dark-mode)
* [The engine](#the-engine)
* [Working days](#working-days)
* [On the web](#on-the-web)
* [Good to know](#good-to-know)
* [Troubleshooting](#troubleshooting)
* [Demo apps](#demo-apps)
</details>

## Install

```sh
flutter pub add nepali_date_picker_kmp
```

It needs Flutter 3.44 or newer. The web needs nothing else. Android and iOS need a few settings.

### Android

`minSdk` 24 or later, `compileSdk` 37.1 and the Kotlin Gradle plugin 2.4 or newer. In
`android/app/build.gradle.kts`:

```kotlin
android {
    compileSdk {
        version = release(37) { minorApiLevel = 1 }
    }
}
```

### iOS

iOS 15 or later, with Swift Package Manager, which Flutter uses by default since 3.44. There is no
CocoaPods version. Two settings in the app:

| Where | Setting |
| --- | --- |
| Xcode build settings | `EXCLUDED_ARCHS[sdk=iphonesimulator*] = x86_64`, because the simulator build is for Apple silicon only |
| `Info.plist` | `CADisableMinimumFrameDurationOnPhone` set to `YES`, which Flutter's template already does |

## Your first picker

```dart
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

// In a dialog. The result is null when the user cancels.
final date = await showNepaliDatePickerDialog();
if (date != null) print('${date.year}-${date.month}-${date.dayOfMonth}');

// On the page. The widget is as tall as the picker, so it fits in any layout.
NepaliDatePicker(
  initialSelectedDate: const SimpleDate(2083, 9, 22),
  onDateSelected: (date) => print(date),
);
```

You give dates as a `SimpleDate(year, month, day)` in Bikram Sambat and get back a `NepaliDate`,
which also carries the weekday, the length of the month and more. Months count from 1 (Baisakh) and
weekdays from 1 (Sunday).

To get the Gregorian date the user picked:

```dart
final ad = await NepaliDateConverter.convertBsToAd(date.year, date.month, date.dayOfMonth);
```

## The pickers

<p align="center">
  <img src=".github/assets/flutter-android.png" alt="Three screens of the Android demo: the month calendar, a dialog in Nepali and two wheels" width="100%">
</p>

### Calendar

<img align="right" width="230" src=".github/assets/pickers/picker.png" alt="A month of Poush 2083 with the 22nd selected">

```dart
NepaliDatePicker(
  onDateSelected: (date) {},
);
```

`onDateSelected` gets the date, or null when the user clears it.

| Option | Default | What it does |
| --- | --- | --- |
| `initialSelectedDate` | none | The date selected at the start. |
| `showModeToggle` | `true` | The pencil that switches to typing. |
| `showTodayButton` | `true` | The shortcut to today. |
| `showEnglishDate` | `false` | The Gregorian date in every cell. |

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/pickers), or see the
[shared options](#options-every-picker-shares).

<br clear="right">

### Range

<img align="right" width="230" src=".github/assets/pickers/range.png" alt="Poush 12 to 23 selected as a range">

```dart
NepaliDateRangePicker(
  onRangeSelected: (start, end) {},
);
```

`end` is null until the user picks the second date.

| Option | Default | What it does |
| --- | --- | --- |
| `initialSelectedStartDate`, `initialSelectedEndDate` | none | The range selected at the start. |
| `showMonthsVertically` | `true` | Scroll through the months. `false` shows one at a time. |
| `showYearPickerAndMonthNavigation` | `true` | The year list and the arrows. |

It also takes `showModeToggle`, `showTodayButton` and `showEnglishDate`.
[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/pickers).

<br clear="right">

### Wheel

<img align="right" width="230" src=".github/assets/pickers/wheel.png" alt="Scrolling wheels for year, month and day">

```dart
NepaliWheelDatePicker(
  onDateChange: (date) {},
);
```

A wheel always has a date, so `onDateChange` also fires once with the first one.

| Option | Default | What it does |
| --- | --- | --- |
| `initialDate` | today | The date it starts on. |
| `itemHeight` | `44` | The height of a row. |
| `visibleItemCount` | `5` | How many rows show. |

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/wheel-docked).

<br clear="right">

### Dropdown field

<img align="right" width="230" src=".github/assets/pickers/docked.png" alt="A text field with a calendar open under it">

```dart
NepaliDatePickerDocked(
  label: 'Date of birth',
  onDateSelected: (date) {},
);
```

A field that opens its calendar right under it. The widget grows while the calendar is open.

| Option | Default | What it does |
| --- | --- | --- |
| `label`, `placeholder` | none | The field's texts. |
| `dateFormatStyle` | `medium` | How the date reads in the field. |
| `showTodayButton` | `true` | The shortcut to today. |

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/wheel-docked).

<br clear="right">

### Dialogs

<img align="right" width="230" src=".github/assets/pickers/dialog.png" alt="The picker in a dialog">

```dart
final date = await showNepaliDatePickerDialog();

final other = await showNepaliDatePickerFullScreenDialog(
  title: 'Select a date',
);
```

Both return the date, or null when the user cancels. They need no `BuildContext`.

| Option | Default | What it does |
| --- | --- | --- |
| `confirmText`, `dismissText` | `OK`, `Cancel` | The buttons. |
| `cornerRadius`, `tonalElevation` | `28`, `6` | The dialog's corners and how raised it looks. Not on the full-screen one. |
| `title` | none | The heading of the full-screen one. |

They take every option of the calendar picker too.
[Try them](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/dialogs).

<br clear="right">

### Typed fields

<img align="right" width="230" src=".github/assets/pickers/fields.png" alt="A date field and a pair of range fields">

```dart
NepaliDateField(
  label: 'Joined on',
  onValueChanged: (date) {},
);

NepaliDateRangeField(
  onRangeChanged: (start, end) {},
);
```

The value is a `SimpleDate`, or null while the text is not a complete date. English and Nepali digits
both work.

| Option | Default | What it does |
| --- | --- | --- |
| `dateFormat` | `yyyy/mm/dd` | The order to type in: `DatePattern.ddSlashMmSlashYyyy` and two more with dashes. |
| `outlined` | `true` | `false` gives a filled field with its own calendar button. |
| `supportingText` | none | A line under the field. |
| `isError` | `false` | Draws the field as wrong. On the range field, `isStartError` and `isEndError`. |
| `enabled`, `readOnly` | `true`, `false` | Lock the field, or let its date be copied but not changed. |
| `confirmButtonText`, `dismissButtonText` | by language | The buttons of the filled field's calendar. |

The first date is `initialValue`, or `initialStartValue` and `initialEndValue`. The labels are `label`
and `placeholder`, or `startLabel` and `endLabel`.
[Try them](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/text-fields).

<br clear="right">

### Month calendar

<img align="right" width="230" src=".github/assets/pickers/calendar.png" alt="A month with both calendars' dates and its events listed below">

```dart
NepaliCalendar(
  showMonthEvents: true,
  events: NepaliPickerEventOptions(events: myEvents),
  onEventTapped: (event) => print(event.id),
);
```

A calendar to browse rather than a picker: it fills its width, shows both dates in every cell, and can
list the month's events.

| Option | Default | What it does |
| --- | --- | --- |
| `showMonthEvents` | `false` | The list of the month's events. |
| `showDaySummary` | `false` | The selected day, written out. |
| `showSecondaryDates` | `true` | The other calendar's date in every cell. |
| `secondaryDateLocale` | `locale` | The language of those dates. |
| `onDaySelected` | none | Called with the tapped day. |
| `onEventTapped` | none | Called with the tapped event, with your `id` and `payload` in it. |

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/calendar).

<br clear="right">

## Options every picker shares

| Option | Default | What it does |
| --- | --- | --- |
| `locale` | English | [Language, digits and date format](#language-and-date-format). |
| `selectableDates` | all | [Which dates can be picked](#limiting-which-dates-can-be-picked). Not on `NepaliCalendar`. |
| `events` | none | [The days to mark](#events-and-holidays). Not on the wheel. |
| `yearRange` | 1970 to 2100 | The years to offer, as `YearRange(2080, 2090)`. |
| `initialCalendarSystem` | Bikram Sambat | Start on `CalendarSystem.gregorian` instead. |
| `showCalendarSystemToggle` | `false` | The B.S. / A.D. switch. |
| `showAdjacentMonthDays` | `false` | The neighbouring months' days in the empty cells. On by default in `NepaliCalendar`, and not on the wheel. |
| `englishDateLocale` | by `locale` | The language of the Gregorian dates that `showEnglishDate` adds. |

<img align="right" width="230" src=".github/assets/pickers/both-calendars.png" alt="Every day with its Gregorian date, and a B.S. / A.D. switch">

To show both calendars and let the user switch between them:

```dart
NepaliDatePicker(
  showEnglishDate: true,
  showCalendarSystemToggle: true,
  onDateSelected: (date) {},
);
```

Whichever calendar is showing, the date you get is Bikram Sambat.

The switch is also a widget of its own, for a toolbar or a settings page:

```dart
NepaliCalendarSystemToggle(
  onCalendarSystemChanged: (system) {},
);
```

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/calendar-switch).

<br clear="right">

## Language and date format

<img align="right" width="230" src=".github/assets/pickers/nepali.png" alt="The picker with Nepali names and digits">

```dart
NepaliDatePicker(
  locale: const NepaliDateLocale(
    language: NepaliLanguage.nepali,
  ),
  onDateSelected: (date) {},
);
```

| `NepaliDateLocale` | Default | Values |
| --- | --- | --- |
| `language` | `english` | `NepaliLanguage.english`, `nepali` |
| `dateFormat` | `long` | See below. |
| `weekDayName`, `monthName` | `full` | `NameFormat.full`, `medium`, `short` |
| `digitScript` | by language | `DigitScript.latin`, `devanagari` |

<br clear="right">

| `NepaliDateFormatStyle` | English | Nepali |
| --- | --- | --- |
| `full` | Thursday, Poush 16, 2083 | बिहिबार, पौष १६, २०८३ |
| `long` | Poush 16, 2083 | पौष १६, २०८३ |
| `medium` | 2083 Poush 16 | २०८३ पौष १६ |
| `shortYmd` | 2083/09/16 | २०८३/०९/१६ |
| `shortMdy` | 09/16/2083 | ०९/१६/२०८३ |
| `compactYmd` | 83/09/16 | ८३/०९/१६ |
| `compactMdy` | 09/16/83 | ०९/१६/८३ |

[Try every combination](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/customization).

## Limiting which dates can be picked

```dart
// From today on
final upcoming = NepaliSelectableDates.after(today, includeDate: true);

// Up to today
final past = NepaliSelectableDates.before(today, includeDate: true);

// A window
final window = NepaliSelectableDates.range(from, to, includeMinDate: true, includeMaxDate: true);

// Several rules at once: a date has to pass all of them
final deliveries = NepaliSelectableDates(
  minDate: today,
  includeMinDate: true,
  excludeWeekend: {7}, // no Saturdays
  excludeClosuresOf: office, // none of the days the office is closed
);

NepaliDatePicker(selectableDates: deliveries, onDateSelected: (date) {});
```

`minDate` and `maxDate` are left out themselves unless you include them. `excludeClosuresOf` takes the
same policy as [working days](#working-days). A rule of your own in Dart
code is not possible, because the pickers run outside Dart.
[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/selectable-dates).

## Events and holidays

<img align="right" width="230" src=".github/assets/pickers/events.png" alt="Saturdays and holidays marked in red">

No holidays are included, because they differ from office to office and year to year. You pass the days
to mark:

```dart
NepaliDatePicker(
  events: const NepaliPickerEventOptions(
    events: [
      NepaliPickerEvent(
        year: 2083, month: 9, dayOfMonth: 27,
        name: 'Local festival',
        kind: NepaliEventKind.religious,
      ),
    ],
  ),
  onDateSelected: (date) {},
);
```

Saturdays are marked as the weekly day off. Marking a day never stops it from being picked; use
[`selectableDates`](#limiting-which-dates-can-be-picked) for that.

<br clear="right">

| `kind` | For | Closes offices |
| --- | --- | :---: |
| `governmentPublic` | Public holidays | yes |
| `religious` | Festivals | yes |
| `regional` | One province or district | yes |
| `observance` | Named days people work on | no |

Up to 3.5.0 a `regional` event left offices open unless you set `closesOffices: true`.

| `NepaliPickerEvent` | What it does |
| --- | --- |
| `closesOffices` | Overrides the kind's own answer for this event. |
| `color` | A colour for this event alone. |
| `indicate` | Adds a dot under the day. |
| `id`, `payload` | Anything you need back from `onEventTapped`, such as a record's id or some JSON. |

| `NepaliPickerEventOptions` | Default | What it does |
| --- | --- | --- |
| `weeklyOffDays` | `[7]` | The weekly days off, 1 for Sunday to 7 for Saturday. |
| `markWeeklyOff`, `markEvents` | `true` | Colour the days off, colour the events. |
| `tintContainer` | `false` | Also tint the circle behind the day. |
| `indicateWeeklyOff` | `false` | Also put a dot on the days off. |
| `describeEvents` | `true` | Let screen readers say the event's name. |
| `weeklyOffColor`, `publicHolidayColor`, `religiousColor`, `regionalColor`, `observanceColor`, `markedContainerColor` | from the theme | Your own colours. |

An event that lasts several days is one event repeated. `spanningDays` repeats it for you:

```dart
final leave = await const NepaliEvent(
  year: 2083, month: 9, dayOfMonth: 19,
  name: 'Winter break', kind: NepaliEventKind.governmentPublic,
).spanningDays(10); // or spanningThrough(const SimpleDate(2083, 9, 28))
```

[Try it](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/events).

## Colours and dark mode

<p align="center">
  <img src=".github/assets/themes.png" alt="The same picker in six palettes, three light and three dark" width="100%">
</p>

Without any setup the pickers use Material's own colours and follow the device's dark mode. To match
your app, set the colours you want to change and apply them once, for example at start-up:

```dart
final scheme = Theme.of(context).colorScheme;

NepaliPickerAppearance.primary = scheme.primary;
NepaliPickerAppearance.onPrimary = scheme.onPrimary;
NepaliPickerAppearance.surface = scheme.surface;
NepaliPickerAppearance.onSurface = scheme.onSurface;
await NepaliPickerAppearance.apply();
```

This covers every picker in the app, and the ones already on screen repaint. Call it again when your
theme changes.

| Colour | Where it shows |
| --- | --- |
| `primary`, `onPrimary` | The selected day, the ring around today, the buttons. |
| `primaryContainer`, `onPrimaryContainer` | The selected year and the ends of a range. |
| `secondaryContainer`, `onSecondaryContainer` | The days inside a range. |
| `surface`, `onSurface` | The background, and the text on it. |
| `surfaceVariant`, `onSurfaceVariant` | Fields, weekday letters and smaller text. |
| `outline` | Borders and dividers. |

To keep the pickers light or dark whatever the device says, set `NepaliPickerAppearance.brightness` to
`NepaliPickerBrightness.light` or `dark` before applying. `NepaliPickerAppearance.reset()` goes back to
Material's colours.

## The engine

`NepaliDateConverter` does the date work without any picker. Every call returns a `Future`. Dates run
from BS 1970 to 2100 and AD 1913 to 2043; anything outside throws an `ArgumentError`.

```dart
final bs = await NepaliDateConverter.convertAdToBs(2026, 12, 31); // 2083, 9, 16
final text = await NepaliDateConverter.formatBsDate(bs); // Poush 16, 2083
```

**Today and conversion**

| Method | Returns |
| --- | --- |
| `todayBs()`, `todayAd()` | Today in Nepal, in either calendar. |
| `currentTime()` | The time in Nepal. |
| `convertAdToBs(y, m, d)`, `convertBsToAd(y, m, d)` | The same day in the other calendar. |
| `bsCalendar(y, m, d)`, `adCalendar(y, m, d)` | The weekday, week and month details of a date, without converting it. |
| `isAdDateConvertible(y, m, d)` | Whether a Gregorian date has a Bikram Sambat one. The first is 13 April 1913. |
| `bsYearRange()`, `adYearRange()`, `adYearRangeForBsYears(a, b)` | The supported years. |

**Months, for drawing your own grid**

| Method | Returns |
| --- | --- |
| `bsMonth(y, m)`, `adMonth(y, m)` | A `NepaliMonthInfo`: the number of days, and the weekdays the month starts and ends on. |
| `totalDaysInBsMonth(y, m)`, `totalDaysInAdMonth(y, m)` | Only the number of days. |
| `adCalendarsInBsMonth(y, m)`, `bsCalendarsInAdMonth(y, m)` | Every day of a month in the other calendar, in one call. |

**Arithmetic**

| Method | Returns |
| --- | --- |
| `addDaysToBsDate(y, m, d, days)` | The date that many days later, or earlier with a negative number. |
| `bsDaysBetween(a, b)`, `adDaysBetween(a, b)` | The days from `a` to `b`, not counting `b`. |
| `compareBsDates(a, b)` | Negative, zero or positive, for sorting. |

**Text**

| Method | Example |
| --- | --- |
| `formatBsDate(date, locale:)`, `formatAdDate(...)` | `Poush 16, 2083`, by [style](#language-and-date-format) |
| `formatBsDateByPattern('yyyy MMMM d, EEEE', date)`, `formatAdDateByPattern(...)` | `२०८३ पौष १६, बिहिबार` |
| `formatTimeByPattern('hh:mm a', time)` | `04:30 pm` |
| `formatBsDateTimeByPattern(pattern, date, time:)`, `formatAdDateTimeByPattern(...)` | A date and a time together. |
| `formatTimeEnglish(time)`, `formatTimeNepali(time)` | `4:30 PM`, `दिउँसो ४ : ३०` |
| `bsMonthName(9)`, `adMonthName(12)`, `weekdayName(5)` | `Poush`, `December`, `Thursday` |
| `localizeDigits('2083-09-16')`, `toLatinDigits(...)` | `२०८३-०९-१६` |

<details>
  <summary>Pattern letters</summary>

| Letters | Meaning | For Thursday, 2083-09-16, 16:05:09 |
| --- | --- | --- |
| `yyyy`, `yy` | Year | `2083`, `83` |
| `MMMM`, `MMM` | Month name, long or medium | `Poush`, `Pou` |
| `MM`, `M` | Month number | `09`, `9` |
| `dd`, `d` | Day | `16`, `16` |
| `EEEE`, `E` | Weekday name, full or medium | `Thursday`, `Thu` |
| `D`, `w` | Day and week of the year | `262`, `38` |
| `HH`, `H` | Hour out of 24 | `16`, `16` |
| `hh`, `h` | Hour out of 12 | `04`, `4` |
| `mm`, `ss` | Minutes, seconds | `05`, `09` |
| `S` to `SSSSSSSSS` | Fraction of a second, one to nine digits | |
| `a`, `A` | Day period | `pm`, `PM` |

The pattern methods write Nepali text by default for Bikram Sambat dates. Pass
`language: NepaliLanguage.english` for English.
</details>

**Storing dates**

```dart
// A moment, as a UTC timestamp
final iso = await NepaliDateConverter.bsDateTimeToIso(
  const SimpleDate(2083, 9, 16),
  time: const SimpleTime(hour: 16, minute: 30),
); // 2026-12-31T10:45:00Z
final back = await NepaliDateConverter.bsDateTimeFromIso(iso); // back.calendar, back.time

// A date on its own
final stored = await NepaliDateFormatter.format(const SimpleDate(2083, 9, 16)); // 2083-09-16
final read = await NepaliDateFormatter.parse('२०८३-०९-१६'); // null when it is not a date
```

For Gregorian dates there are `adDateTimeToIso` and `adDateTimeFromIso`. `NepaliTimeFormatter` stores a
time on its own, as `16:30:00`.
[See all of it run](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/utilities).

## Working days

A `NepaliCalendarPolicy` is one office's calendar: its weekly days off and the days it closes.

```dart
final office = NepaliCalendarPolicy(
  weeklyOffDays: {7}, // Saturday
  events: [
    const NepaliEvent(
      year: 2083, month: 9, dayOfMonth: 27,
      name: 'Local festival', kind: NepaliEventKind.religious,
    ),
  ],
);

final deadline = await office.addWorkingDays(const SimpleDate(2083, 9, 16), 10); // 2083-9-29
```

| Method | Returns |
| --- | --- |
| `addWorkingDays(from, days)` | The date that many working days away. Negative goes back. |
| `workingDaysBetween(start, end)` | How many there are, not counting `end`. |
| `nextWorkingDay(from)` | The first one, which can be `from` itself. |
| `isNonWorkingDay(date)` | Whether the office is closed. |
| `statusOf(date)`, `monthStatus(y, m)` | A `NepaliDayStatus` for a day, or for every day of a month: closed or open, why, and its events. |
| `eventsOn(date)`, `eventsIn(y, m)` | The events of a day or a month. |

The same object works as `excludeClosuresOf` in a picker, so what can be picked and what is counted
always match.

## On the web

<p align="center">
  <a href="https://shivathapaa.github.io/Nepali-Date-Picker/flutter/"><img src=".github/assets/flutter-web.png" alt="The live demo in a browser" width="100%"></a>
</p>

Since 3.5.0, `flutter run -d chrome` and `flutter build web` work without setup, with or without
`--wasm`. The pickers there are this library's own web components. They add one file of 85 kB gzipped,
which your app serves itself. Android and iOS apps leave it out.

The code is the same. A few options have no effect or work differently:

| Option | On the web |
| --- | --- |
| `showModeToggle` | A calendar has no typing mode. Use `NepaliDateField` or `NepaliDatePickerDocked` to type a date. |
| `showMonthsVertically`, `showYearPickerAndMonthNavigation` | Always one month at a time, with arrows and a list of years. |
| `outlined: false` on a field | The calendar picks at once and has no confirm button. A range field opens one per date. |
| `yearRange` | Other years still show, but their days cannot be picked. `NepaliCalendar` shows every supported year. |
| `itemHeight`, `visibleItemCount` | Always five rows of the same height. |
| `selectableDates` on the wheel | Only the first and last date apply. |
| `locale` and the other locales | Only the language applies, with its own digits and full names. |
| `dateFormatStyle` | The field shows the date the way it is typed. |
| `tintContainer`, `indicateWeeklyOff`, `markedContainerColor`, `tonalElevation` | No effect. |
| `NepaliPickerAppearance` | `primary`, `onPrimary`, `secondaryContainer`, `surface`, `onSurface`, `onSurfaceVariant` and `outline` apply. |

A picker is up to 360 pixels wide and centred, `NepaliCalendar` up to 560. Fields fill their width.

If a menu or another Flutter widget opens on top of a picker, wrap it in
[`pointer_interceptor`](https://pub.dev/packages/pointer_interceptor), or the picker under it gets the
clicks. The two dialogs need nothing.

## Good to know

- The engine answers through a platform channel, so every call is a `Future`.
- On Android and iOS the pickers are native Material3 views, built with Compose. Typed fields use the
  phone's own keyboard and text selection.
- Android, iOS and the web are supported. For desktop, use the
  [Compose library](./README.md).
- Give a picker a new `key` to restart it with other initial values, as you would for a text field.

## Troubleshooting

| What you see | What to do |
| --- | --- |
| Android: `compileSdk` is too low | Set it to 37.1 as shown under [Android](#android). |
| iOS: `found architecture 'arm64', required architecture 'x86_64'` | Add the `EXCLUDED_ARCHS` setting shown under [iOS](#ios). |
| iOS: the app stops at launch in `PlistSanityCheck` | Add the `Info.plist` setting shown under [iOS](#ios). |
| iOS: the project still builds with CocoaPods only | Turn Swift Package Manager on: `flutter config --enable-swift-package-manager`. |
| `ArgumentError` from the engine | The date does not exist or is outside the supported years. |
| `PlatformException(channel-error …)` in a test, or a widget test that never ends | Tests run without the engine. Keep the calls behind a class of your own and replace it in tests, or run them as integration tests. |

## Demo apps

- [`sample/flutterApp`](./sample/flutterApp) is the app behind the
  [live demo](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/) and the
  [Android download](https://github.com/shivathapaa/Nepali-Date-Picker/releases/latest/download/nepali-date-picker-flutter-sample.apk).
  In the browser, every screen has a button that opens its code.
- [`example`](./flutter/nepali_date_picker_kmp/example) is a small app in one file.

The same calendar is available for [Kotlin and Compose](./README.md), [Swift](./README-spm.md),
[JavaScript and the web](./README-js.md) and
[Python](https://github.com/shivathapaa/nepali_calendar_utils).

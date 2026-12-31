# nepali_date_picker_kmp

<img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/banner-flutter.png" alt="The Nepali date picker in a Flutter app on a phone and in a browser" width="100%">

Nepali (Bikram Sambat) date pickers and BS/AD date conversion for Flutter, on Android, iOS and the
web.

**[Try every picker in your browser](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/)** |
[Full guide](https://github.com/shivathapaa/Nepali-Date-Picker/blob/main/README-flutter.md) |
[Android demo app](https://github.com/shivathapaa/Nepali-Date-Picker/releases/latest/download/nepali-date-picker-flutter-sample.apk)

## Pickers

| [Calendar](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/pickers) | [Range](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/pickers) | [Wheel](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/wheel-docked) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/picker.png" alt="A month of Poush 2083 with the 22nd selected" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/range.png" alt="Poush 12 to 23 selected as a range" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/wheel.png" alt="Scrolling wheels for year, month and day" width="240"> |
| `NepaliDatePicker` | `NepaliDateRangePicker` | `NepaliWheelDatePicker` |

| [Dialog](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/dialogs) | [Dropdown field](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/wheel-docked) | [Month calendar](https://shivathapaa.github.io/Nepali-Date-Picker/flutter/#/calendar) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/dialog.png" alt="The picker in a dialog" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/docked.png" alt="A text field with a calendar open under it" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/calendar.png" alt="A month with both calendars' dates and its events listed below" width="240"> |
| `showNepaliDatePickerDialog()` | `NepaliDatePickerDocked` | `NepaliCalendar` |

There are typed fields too: `NepaliDateField` and `NepaliDateRangeField`.

## Get started

```sh
flutter pub add nepali_date_picker_kmp
```

```dart
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

// Ask for a date. Null when the user cancels.
final date = await showNepaliDatePickerDialog();

// Or put a picker on the page.
NepaliDatePicker(onDateSelected: (date) => print(date));

// Convert between the calendars.
final bs = await NepaliDateConverter.convertAdToBs(2026, 12, 31); // 2083, 9, 16
final ad = await NepaliDateConverter.convertBsToAd(2083, 9, 16); // 2026, 12, 31
```

The web needs no setup. Android and iOS need these:

| Platform | Needs |
| --- | --- |
| **Android** | `minSdk` 24, `compileSdk` 37.1 and the Kotlin Gradle plugin 2.4 or newer. In `android/app/build.gradle.kts`: `compileSdk { version = release(37) { minorApiLevel = 1 } }` |
| **iOS** | iOS 15 and Swift Package Manager, Flutter's default since 3.44. In Xcode's build settings: `EXCLUDED_ARCHS[sdk=iphonesimulator*] = x86_64` |

## Make it yours

| Both calendars | In Nepali | Your events |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/both-calendars.png" alt="Every day with its Gregorian date, and a B.S. / A.D. switch" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/nepali.png" alt="The picker with Nepali names and digits" width="240"> | <img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/pickers/events.png" alt="Saturdays and holidays marked in red" width="240"> |

All of these are options of the calendar, the range picker and the dialogs, and most work on every
picker:

```dart
NepaliDatePicker(
  showEnglishDate: true, // the Gregorian date in every cell
  showCalendarSystemToggle: true, // the B.S. / A.D. switch
  locale: const NepaliDateLocale(language: NepaliLanguage.nepali),
  selectableDates: NepaliSelectableDates.after(const SimpleDate(2083, 9, 16)),
  events: const NepaliPickerEventOptions(
    events: [
      NepaliPickerEvent(
        year: 2083, month: 9, dayOfMonth: 27,
        name: 'Local festival', kind: NepaliEventKind.religious,
      ),
    ],
  ),
  onDateSelected: (date) {},
);
```

And they follow your colours, light or dark:

<img src="https://raw.githubusercontent.com/shivathapaa/Nepali-Date-Picker/main/.github/assets/themes.png" alt="The same picker in six palettes, three light and three dark" width="100%">

```dart
NepaliPickerAppearance.primary = const Color(0xFF4C662B);
await NepaliPickerAppearance.apply();
```

## Dates without a picker

```dart
final today = await NepaliDateConverter.todayBs();

final text = await NepaliDateConverter.formatBsDateByPattern(
  'yyyy MMMM d, EEEE',
  today.toSimpleDate(),
  language: NepaliLanguage.nepali,
); // २०८३ पौष १६, बिहिबार

final office = NepaliCalendarPolicy(weeklyOffDays: {7}, events: []);
final deadline = await office.addWorkingDays(today.toSimpleDate(), 10);
```

Month grids, arithmetic, ISO 8601, Devanagari digits and working days are all in the
[guide](https://github.com/shivathapaa/Nepali-Date-Picker/blob/main/README-flutter.md#the-engine).
Dates run from BS 1970 to 2100 (AD 1913 to 2043), and the same engine powers the Kotlin, Swift,
JavaScript and Python packages, so they all agree.

## Good to know

- Every engine call returns a `Future`.
- On Android and iOS the pickers are native Material3 views. On the web they are the library's own
  web components, and [a few display options](https://github.com/shivathapaa/Nepali-Date-Picker/blob/main/README-flutter.md#on-the-web)
  have no effect there.
- No holidays are included. You decide which days to mark.
- For desktop, use the
  [Compose library](https://github.com/shivathapaa/Nepali-Date-Picker#readme).

Questions and bugs: [GitHub issues](https://github.com/shivathapaa/Nepali-Date-Picker/issues).

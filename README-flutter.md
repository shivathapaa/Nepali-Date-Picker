# Nepali Date Picker for Flutter

The Flutter distribution of this library is the pub.dev package
[`nepali_date_picker_kmp`](https://pub.dev/packages/nepali_date_picker_kmp), a plugin that
bridges the compiled Kotlin Multiplatform engine and pickers in this repository. The same
binaries ship to every channel, so the Flutter, Android, iOS, JS and JVM answers always agree.

```yaml
dependencies:
  nepali_date_picker_kmp: ^3.5.0
```

```dart
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

final bs = await NepaliDateConverter.convertAdToBs(2026, 9, 20);
final picked = await showNepaliDatePickerDialog();
```

What it carries:

- The `:core` engine behind async facades: conversion, month grids, arithmetic, formatting,
  digit localization, ISO 8601, wire formatters, events, policies and working-day math, with the
  same curated surface as the npm package.
- The `:ui` Compose Material3 pickers as embedded widgets and native dialogs, themed through the
  same appearance proxy the Swift host uses. On the web the same widgets hold this repository's web
  components, drawn in the same Material colours.

Platform notes:

- Android, iOS and the web _(3.5.0)_. Desktop consumers use the Maven artifacts directly.
- The web needs no setup, builds to JavaScript or WebAssembly, and loads everything it runs from the
  app itself. A few options have no counterpart there; the package README lists them.
- Android needs `compileSdk` 37.1, `minSdk` 24 or later and the Kotlin Gradle plugin 2.4 or newer.
  Set the platform in `android/app/build.gradle.kts` with
  `compileSdk { version = release(37) { minorApiLevel = 1 } }`.
- iOS needs iOS 15 and Swift Package Manager (the Flutter default since 3.44). There is no
  CocoaPods support.

The full API and the current limitations are documented in the
[package README](./flutter/nepali_date_picker_kmp/README.md). A multi-page showcase lives beside
the other platforms in [`sample/flutterApp`](./sample/flutterApp); every release also carries it as
an installable
[Android APK](https://github.com/shivathapaa/Nepali-Date-Picker/releases/latest/download/nepali-date-picker-flutter-sample.apk).

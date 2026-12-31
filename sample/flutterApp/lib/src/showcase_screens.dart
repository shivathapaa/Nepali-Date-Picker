// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';

import 'screens/calendar_screen.dart';
import 'screens/calendar_switch_screen.dart';
import 'screens/chrome_screen.dart';
import 'screens/composing_rules_screen.dart';
import 'screens/customization_screen.dart';
import 'screens/dialogs_screen.dart';
import 'screens/engine_queries_screen.dart';
import 'screens/event_queries_screen.dart';
import 'screens/events_screen.dart';
import 'screens/field_states_screen.dart';
import 'screens/pickers_screen.dart';
import 'screens/selectable_dates_screen.dart';
import 'screens/text_fields_screen.dart';
import 'screens/utilities_screen.dart';
import 'screens/wheel_docked_screen.dart';

/// One screen of the showcase, as the index lists it.
class ShowcaseScreen {
  const ShowcaseScreen(this.path, this.title, this.file, this.builder);

  /// The screen's address. A browser shows it after the `#`, so a page can be
  /// linked to, reloaded and stepped back from.
  final String path;

  final String title;

  /// The file in `lib/src/screens` the screen is written in.
  final String file;

  final Widget Function() builder;
}

/// Every screen under the heading it is listed under, in the order the Compose
/// and SwiftUI showcases use.
const showcaseSections = <(String, List<ShowcaseScreen>)>[
  (
    'Pickers',
    [
      ShowcaseScreen(
        '/pickers',
        'Pickers',
        'pickers_screen.dart',
        PickersScreen.new,
      ),
      ShowcaseScreen(
        '/calendar-switch',
        'Calendar switch',
        'calendar_switch_screen.dart',
        CalendarSwitchScreen.new,
      ),
      ShowcaseScreen(
        '/wheel-docked',
        'Wheel & Docked',
        'wheel_docked_screen.dart',
        WheelDockedScreen.new,
      ),
      ShowcaseScreen(
        '/dialogs',
        'Dialogs',
        'dialogs_screen.dart',
        DialogsScreen.new,
      ),
      ShowcaseScreen(
        '/chrome',
        'Chrome and dimensions',
        'chrome_screen.dart',
        ChromeScreen.new,
      ),
      ShowcaseScreen(
        '/customization',
        'Customization',
        'customization_screen.dart',
        CustomizationScreen.new,
      ),
    ],
  ),
  (
    'Fields',
    [
      ShowcaseScreen(
        '/text-fields',
        'Text fields',
        'text_fields_screen.dart',
        TextFieldsScreen.new,
      ),
      ShowcaseScreen(
        '/field-states',
        'Field states',
        'field_states_screen.dart',
        FieldStatesScreen.new,
      ),
      ShowcaseScreen(
        '/selectable-dates',
        'Selectable dates',
        'selectable_dates_screen.dart',
        SelectableDatesScreen.new,
      ),
      ShowcaseScreen(
        '/composing-rules',
        'Composing rules',
        'composing_rules_screen.dart',
        ComposingRulesScreen.new,
      ),
    ],
  ),
  (
    'Calendar',
    [
      ShowcaseScreen(
        '/calendar',
        'Month calendar',
        'calendar_screen.dart',
        CalendarScreen.new,
      ),
    ],
  ),
  (
    'Events',
    [
      ShowcaseScreen(
        '/events',
        'Events',
        'events_screen.dart',
        EventsScreen.new,
      ),
      ShowcaseScreen(
        '/event-queries',
        'Event queries',
        'event_queries_screen.dart',
        EventQueriesScreen.new,
      ),
    ],
  ),
  (
    'Engine',
    [
      ShowcaseScreen(
        '/utilities',
        'Utilities',
        'utilities_screen.dart',
        UtilitiesScreen.new,
      ),
      ShowcaseScreen(
        '/engine-queries',
        'Engine queries',
        'engine_queries_screen.dart',
        EngineQueriesScreen.new,
      ),
    ],
  ),
];

/// The screen at [path], or null for the start page and for an unknown address.
ShowcaseScreen? screenAt(String path) {
  for (final (_, screens) in showcaseSections) {
    for (final screen in screens) {
      if (screen.path == path) return screen;
    }
  }
  return null;
}

/// Tells a demo which screen it is on.
class CurrentScreen extends InheritedWidget {
  const CurrentScreen({super.key, required this.screen, required super.child});

  final ShowcaseScreen screen;

  static ShowcaseScreen? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CurrentScreen>()?.screen;

  @override
  bool updateShouldNotify(CurrentScreen oldWidget) =>
      screen != oldWidget.screen;
}

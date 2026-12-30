// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';
import 'package:nepali_date_picker_kmp/src/bridge.dart' as bridge;
import 'package:nepali_date_picker_kmp/src/messages.g.dart';
import 'package:nepali_date_picker_kmp/src/web/css_color.dart';
import 'package:nepali_date_picker_kmp/src/web/theme.dart';

import '../recording_host_api.dart';

/// The declarations of every rule in [css], in order.
List<Map<String, String>> rulesIn(String css) => <Map<String, String>>[
  for (final rule in RegExp(
    r'\[data-nepali-picker\]\{([^}]*)\}',
  ).allMatches(css))
    <String, String>{
      for (final declaration in rule[1]!.split(';'))
        if (declaration.isNotEmpty)
          declaration.split(':').first: declaration
              .split(':')
              .skip(1)
              .join(':'),
    },
];

Color colorOf(String hex) =>
    Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

double contrast(Color a, Color b) {
  final (first, second) = (a.computeLuminance(), b.computeLuminance());
  final (light, dark) = first > second ? (first, second) : (second, first);
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  Future<AppearanceDto> applied() async {
    final host = RecordingHostApi();
    bridge.pickerHostApi = host;
    await NepaliPickerAppearance.apply();
    return host.appearances.single;
  }

  tearDown(() async {
    bridge.pickerHostApi = RecordingHostApi();
    await NepaliPickerAppearance.reset();
  });

  test('without an appearance both brightnesses follow the device', () {
    final css = themeCss(null);
    final [light, dark] = rulesIn(css);

    expect(css, contains('@media (prefers-color-scheme: dark)'));
    expect(light['color-scheme'], 'light');
    expect(light['--ndp-accent'], '#6750a4');
    expect(dark['color-scheme'], 'dark');
    expect(dark['--ndp-accent'], '#d0bcff');
  });

  test('a pinned brightness leaves the device out of it', () async {
    NepaliPickerAppearance.brightness = NepaliPickerBrightness.dark;
    final css = themeCss(await applied());

    expect(css, isNot(contains('@media')));
    expect(rulesIn(css).single['color-scheme'], 'dark');
  });

  test('a role that is set replaces Material\'s and the rest stay', () async {
    NepaliPickerAppearance.primary = const Color(0xFF006E1C);
    NepaliPickerAppearance.surface = const Color(0xFFFFFFFF);
    final [light, dark] = rulesIn(themeCss(await applied()));

    for (final rule in <Map<String, String>>[light, dark]) {
      expect(rule['--ndp-accent'], '#006e1c');
      expect(rule['--ndp-today-ring'], '#006e1c');
      expect(rule['--ndp-holiday-religious'], '#006e1c');
      expect(rule['--ndp-hover'], contains('#006e1c'));
      expect(rule['--ndp-bg'], '#ffffff');
    }
    expect(light['--ndp-text'], '#1d1b20');
    expect(dark['--ndp-text'], '#e6e0e9');
  });

  test('every text colour can be read on what it is drawn over', () {
    for (final rule in rulesIn(themeCss(null))) {
      Color role(String name) => colorOf(rule['--ndp-$name']!);
      final scheme = rule['color-scheme'];
      void readable(String what, Color text, Color background) => expect(
        contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '$what in $scheme',
      );

      for (final name in <String>['text', 'muted', 'accent', 'error']) {
        readable(name, role(name), role('bg'));
      }
      readable('a selected day', role('on-accent'), role('accent'));
      readable('a day in a range', role('text'), role('in-range'));
      for (final name in <String>[
        'weekly-off',
        'holiday-public',
        'holiday-religious',
        'holiday-regional',
        'holiday-observance',
      ]) {
        readable(name, role(name), role('bg'));
        // Inside a range a mark leans a fifth of the way to the text colour.
        final leaning = Color.lerp(role(name), role('text'), 0.2)!;
        readable('$name in a range', leaning, role('in-range'));
      }
    }
  });

  test('colours are written with their alpha only when they have one', () {
    expect(cssColor(0xFF00AA0F), '#00aa0f');
    expect(cssColor(0x80112233), '#11223380');
    expect(cssColor(0x00000001), '#00000100');
  });
}

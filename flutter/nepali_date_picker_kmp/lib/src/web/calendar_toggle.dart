// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../model/locale.dart';
import 'picker_params.dart';

/// Drawn like the switch above the calendars, in the same colours.
const String _css = '''
[role=radiogroup] {
  display: flex;
  gap: 2px;
  width: fit-content;
  padding: 3px;
  border-radius: 999px;
  background: var(--ndp-in-range);
}
button {
  min-width: 44px;
  padding: 5px 10px;
  border: 0;
  border-radius: 999px;
  background: transparent;
  color: var(--ndp-text);
  font: 600 0.8rem var(--ndp-font, system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif);
  cursor: pointer;
}
button:hover {
  background: var(--ndp-hover);
}
button[aria-checked=true] {
  background: var(--ndp-accent);
  color: var(--ndp-on-accent);
}
button:focus-visible {
  outline: 2px solid var(--ndp-accent);
  outline-offset: 1px;
}
''';

/// The Bikram Sambat and Gregorian switch on its own. It keeps its selection
/// and reports the era of each new one, 1 for Gregorian and 2 for Bikram
/// Sambat.
web.HTMLElement createCalendarToggle(
  PickerParams params,
  void Function(int era) onChanged,
) {
  final nepali = params.language == 'ne';
  final host = web.document.createElement('div') as web.HTMLElement;
  final shadow = host.attachShadow(web.ShadowRootInit(mode: 'open'));
  shadow.adoptedStyleSheets = <web.CSSStyleSheet>[
    web.CSSStyleSheet()..replaceSync(_css),
  ].toJS;
  final group = web.document.createElement('div')
    ..setAttribute('role', 'radiogroup')
    ..setAttribute('aria-label', nepali ? 'पात्रो' : 'Calendar');
  shadow.append(group);

  final buttons = <int, web.Element>{};
  void select(int era) {
    for (final MapEntry(key: other, value: button) in buttons.entries) {
      button.setAttribute('aria-checked', '${other == era}');
    }
  }

  void add(CalendarSystem system, String label, String description) {
    final button = web.document.createElement('button')
      ..setAttribute('type', 'button')
      ..setAttribute('role', 'radio')
      ..setAttribute('aria-label', '$label, $description')
      ..textContent = label;
    button.addEventListener(
      'click',
      ((web.Event _) {
        if (button.getAttribute('aria-checked') == 'true') return;
        select(system.era);
        onChanged(system.era);
      }).toJS,
    );
    buttons[system.era] = button;
    group.append(button);
  }

  add(
    CalendarSystem.bikramSambat,
    nepali ? 'बि.सं.' : 'B.S.',
    nepali
        ? 'बिक्रम सम्बत् क्यालेन्डर हेर्नुहोस्'
        : 'Show the Bikram Sambat calendar',
  );
  add(
    CalendarSystem.gregorian,
    nepali ? 'ई.सं.' : 'A.D.',
    nepali
        ? 'ईस्वी सम्बत् क्यालेन्डर हेर्नुहोस्'
        : 'Show the Gregorian calendar',
  );
  select(params.integer('initialCalendarSystemEra', 2));
  return host;
}

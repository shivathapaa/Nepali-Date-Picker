// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../messages.g.dart';
import '../model/simple_types.dart';
import 'element_spec.dart';
import 'picker_library.dart';
import 'theme.dart';

/// A picker element on the page.
extension type PickerElement._(web.HTMLElement _) implements web.HTMLElement {
  /// Creates the element [spec] describes. [PickerLibrary] has to be loaded,
  /// since that is what registers the element.
  factory PickerElement(ElementSpec spec) {
    final element = PickerElement._(
      web.document.createElement(spec.tag) as web.HTMLElement,
    );
    for (final MapEntry(key: name, :value) in spec.properties.entries) {
      element[name] = switch (value) {
        final bool flag => flag.toJS,
        _ => '$value'.toJS,
      };
    }
    if (spec.refuses case final refuses?) {
      element['isDateDisabled'] = ((JsDate date) => refuses(
        simpleDate(date),
      ).toJS).toJS;
    }
    for (final MapEntry(key: name, :value) in spec.colors.entries) {
      element.style.setProperty(name, value);
    }
    return element;
  }

  /// The committed date, `YYYY-MM-DD` or empty.
  external String get value;

  external String get min;
  external set min(String value);

  /// The date the text spells right now, `YYYY-MM-DD` or empty.
  external String get typedValue;
  external String get typedStart;
  external String get typedEnd;

  external void show();

  /// Runs [handler] with the payload of every [type] event.
  void on(String type, void Function(JSObject? detail) handler) {
    addEventListener(
      type,
      ((web.Event event) {
        handler((event as web.CustomEvent).detail as JSObject?);
      }).toJS,
    );
  }

  /// Runs [handler] whenever the user types into the element.
  void onTyping(void Function() handler) {
    addEventListener('input', ((web.Event _) => handler()).toJS);
  }
}

/// The payload of a `change` or `day-select` event.
extension type DateDetail._(JSObject _) implements JSObject {
  external JsDate get bs;
}

/// The payload of a range's `change` event.
extension type RangeDetail._(JSObject _) implements JSObject {
  external JsDate? get start;
  external JsDate? get end;
}

/// The payload of an `event-select` event.
extension type EventDetail._(JSObject _) implements JSObject {
  external EventInput get event;
}

/// An event as the elements carry it.
extension type EventInput._(JSObject _) implements JSObject {
  external String get date;
  external String? get name;
  external String get kind;
  external bool get closesOffices;
  external String? get id;
  external String? get payload;

  EventDto toDto() {
    final day = dateOf(date)!;
    return EventDto(
      year: day.year,
      month: day.month,
      dayOfMonth: day.dayOfMonth,
      name: name ?? '',
      kind: EventKindDto.values[eventKindNames.indexOf(kind)],
      closesOffices: closesOffices,
      id: id,
      payload: payload,
    );
  }
}

/// The date `YYYY-MM-DD` text spells, or null for empty text.
SimpleDate? dateOf(String iso) {
  if (iso.isEmpty) return null;
  final [year, month, day] = iso.split('-').map(int.parse).toList();
  return SimpleDate(year, month, day);
}

DateDto? dateDtoOf(String iso) => switch (dateOf(iso)) {
  null => null,
  final date => DateDto(
    year: date.year,
    month: date.month,
    dayOfMonth: date.dayOfMonth,
  ),
};

/// Draws every element the plugin puts on the page in one set of colours.
abstract final class PickerTheme {
  static web.CSSStyleSheet? _sheet;

  /// Uses [appearance] from now on, or Material's own colours for null.
  /// Elements already on the page repaint.
  static void apply(AppearanceDto? appearance) {
    // A constructed sheet needs no exception in a page's content security
    // policy, which an inline style element would.
    final sheet = _sheet ??= web.CSSStyleSheet();
    sheet.replaceSync(themeCss(appearance));
    final adopted = web.document.adoptedStyleSheets.toDart;
    if (!adopted.any((other) => other.strictEquals(sheet).toDart)) {
      web.document.adoptedStyleSheets = <web.CSSStyleSheet>[
        ...adopted,
        sheet,
      ].toJS;
    }
  }

  /// Marks [element] and what it holds as drawn by the plugin.
  static void adopt(web.HTMLElement element) {
    if (_sheet == null) apply(null);
    element.setAttribute(themedAttribute, '');
  }
}

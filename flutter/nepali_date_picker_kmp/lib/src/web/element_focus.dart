// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../pickers/html_picker_view.dart';

/// What the browser stops at when the user presses Tab.
const String _stops =
    'button:not(:disabled),input:not(:disabled),select:not(:disabled),[tabindex]';

/// Connects the browser's focus inside [content] to [link], and places
/// [content] in [host] between two guards that notice Tab leaving it.
void linkFocus(
  web.HTMLElement host,
  web.HTMLElement content,
  PickerFocusLink link,
) {
  final before = _guard();
  final after = _guard();
  host
    ..append(before)
    ..append(content)
    ..append(after);

  void onGuard(web.HTMLElement guard, {required bool last}) {
    guard.addEventListener(
      'focus',
      ((web.FocusEvent event) {
        final from = event.relatedTarget as web.Node?;
        if (from != null && content.contains(from)) {
          link.tabbedPast(forward: last);
        } else {
          // Tab came in from the page around the Flutter view.
          _focusStop(content, last: last);
        }
      }).toJS,
    );
  }

  onGuard(before, last: false);
  onGuard(after, last: true);

  content.addEventListener(
    'focusin',
    ((web.Event _) => link.browserMoved(inside: true)).toJS,
  );
  content.addEventListener(
    'focusout',
    ((web.FocusEvent event) {
      final to = event.relatedTarget as web.Node?;
      // A guard decides for itself which widget comes next.
      if (to != null && host.contains(to)) return;
      link.browserMoved(inside: false);
    }).toJS,
  );
  // Flutter answers focus arriving in its view by focusing its first widget,
  // which would take it straight back from the picker.
  host.addEventListener(
    'focusin',
    ((web.Event event) => event.stopPropagation()).toJS,
  );

  link
    // A text field that is losing Flutter's focus still holds on to the
    // browser's until it has closed, so the move waits for that.
    ..enter = (({required bool last}) =>
        Timer.run(() => _focusStop(content, last: last)))
    ..leave = () {
      final active = web.document.activeElement;
      if (active != null && content.contains(active)) {
        (active as web.HTMLElement).blur();
      }
    };
}

web.HTMLElement _guard() =>
    web.document.createElement('span') as web.HTMLElement
      ..tabIndex = 0
      ..style.outline = 'none';

void _focusStop(web.HTMLElement content, {required bool last}) {
  final stops = _stopsIn(content);
  if (stops.isEmpty) return;
  (last ? stops.last : stops.first).focus(
    web.FocusOptions(preventScroll: true),
  );
}

/// The controls Tab stops at under [root] in page order, the ones inside an
/// element's shadow tree included.
List<web.HTMLElement> _stopsIn(web.Element root) {
  final stops = <web.HTMLElement>[];
  void visit(web.HTMLCollection children) {
    for (var index = 0; index < children.length; index += 1) {
      final child = children.item(index)!;
      if (child.matches(_stops) && (child as web.HTMLElement).tabIndex >= 0) {
        stops.add(child);
      }
      if (child.shadowRoot case final shadow?) visit(shadow.children);
      visit(child.children);
    }
  }

  visit(root.children);
  return stops;
}

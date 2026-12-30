// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../messages.g.dart';
import '../pickers/html_picker_view.dart';
import '../pickers/platform_picker_view.dart';
import 'calendar_toggle.dart';
import 'element_focus.dart';
import 'element_spec.dart';
import 'js_mapping.dart';
import 'picker_element.dart';
import 'picker_library.dart';
import 'picker_params.dart';

/// Room around an element for its shadow and its focus ring, in pixels.
const double _margin = 4;

/// Room under an open popover for its shadow, in pixels.
const double _popoverMargin = 16;

/// Creates the element behind the platform view [viewId], as the view factory
/// the plugin registers.
///
/// The view is empty until the pickers' module has loaded, which only the
/// first one waits for.
Object createWebPickerView(int viewId, {Object? params}) {
  final view = _WebPickerView(
    viewId,
    PickerParams(
      (params ?? const <Object?, Object?>{}) as Map<Object?, Object?>,
    ),
  );
  unawaited(view.fill());
  return view.host;
}

class _WebPickerView {
  _WebPickerView(this.viewId, this.params) {
    host.style
      ..width = '100%'
      ..height = '100%';
    content.style
      ..boxSizing = 'border-box'
      ..display = 'flex'
      ..flexWrap = 'wrap'
      ..justifyContent = 'center'
      ..gap = '12px'
      ..padding = '${_margin}px';
    PickerTheme.adopt(host);
    linkFocus(host, content, PickerFocusLink.of(viewId));
    // A part of the element that scrolls keeps the gestures that scroll it.
    // Flutter would otherwise scroll its own page with them.
    host
      ..addEventListener(
        'wheel',
        ((web.WheelEvent event) {
          if (_isOnScroller(event)) event.stopPropagation();
        }).toJS,
      )
      ..addEventListener(
        'pointermove',
        ((web.PointerEvent event) {
          if (event.pointerType == 'touch' && _isOnScroller(event)) {
            event.stopPropagation();
          }
        }).toJS,
      );
  }

  final int viewId;
  final PickerParams params;
  final web.HTMLElement host =
      web.document.createElement('div') as web.HTMLElement;
  final web.HTMLElement content =
      web.document.createElement('div') as web.HTMLElement;

  late final PickerLibrary _engine;
  final PickerViewEventHub _hub = PickerViewEventHub.instance;
  void Function()? _onFirstLayout;

  Future<void> fill() async {
    if (params.variant == 'calendarSystemToggle') {
      content.append(
        createCalendarToggle(
          params,
          (era) => _hub.onCalendarSystemChanged(viewId, era),
        ),
      );
      _reportHeight();
      return;
    }
    try {
      _engine = await PickerLibrary.load();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'nepali_date_picker_kmp',
          context: ErrorDescription('while showing a picker'),
        ),
      );
      return;
    }
    final elements = <PickerElement>[
      for (final spec in elementsFor(params, EngineCalendar(_engine)))
        PickerElement(spec)
          ..style.display = 'block'
          ..style.flex = spec.width == ElementWidth.fill ? '1 1 240px' : 'none'
          ..style.width = spec.width.css,
    ];
    _listen(elements);
    for (final element in elements) {
      content.append(element);
    }
    if (sharedTextOf(params) case final text?) content.append(_note(text));
    _reportHeight(elements);
  }

  /// A line of supporting text, drawn like the one under a single field.
  web.HTMLElement _note(String text) {
    final rejected = params.flag('isStartError') || params.flag('isEndError');
    return web.document.createElement('div') as web.HTMLElement
      ..textContent = text
      ..style.flex = '1 0 100%'
      ..style.color = 'var(${rejected ? '--ndp-error' : '--ndp-muted'})'
      ..style.font = '0.75rem system-ui, sans-serif';
  }

  void _listen(List<PickerElement> elements) {
    final element = elements.first;
    switch (params.variant) {
      case 'rangePicker':
        element.on('change', (detail) {
          final range = detail! as RangeDetail;
          _hub.onRangeSelected(
            viewId,
            _calendarOf(range.start),
            _calendarOf(range.end),
          );
        });
      case 'dateField':
        _reportText(
          <PickerElement>[element],
          () => <String>[element.typedValue],
          (dates) {
            _hub.onValueChanged(viewId, dateDtoOf(dates.single));
          },
        );
      case 'rangeField' when elements.length == 1:
        _reportText(
          elements,
          () => <String>[element.typedStart, element.typedEnd],
          _reportRange,
        );
      case 'rangeField':
        // The end cannot come before the start its neighbour holds.
        final end = elements.last;
        final earliest = end.min;
        void follow() =>
            end.min = element.value.isEmpty ? earliest : element.value;
        follow();
        element
          ..on('change', (_) => follow())
          ..on('clear', (_) => follow());
        _reportText(
          elements,
          () => <String>[element.typedValue, end.typedValue],
          _reportRange,
        );
      case 'calendar':
        element
          ..on('day-select', _reportDate)
          ..on('event-select', (detail) {
            _hub.onEventTapped(viewId, (detail! as EventDetail).event.toDto());
          });
      case 'wheel':
        element.on('change', _reportDate);
        _onFirstLayout = () =>
            _hub.onDateSelected(viewId, _calendarOfIso(element.value));
      default:
        element
          ..on('change', _reportDate)
          ..on('clear', (_) => _hub.onDateSelected(viewId, null));
    }
  }

  void _reportDate(JSObject? detail) =>
      _hub.onDateSelected(viewId, _calendarOf((detail! as DateDetail).bs));

  void _reportRange(List<String> dates) => _hub.onRangeValueChanged(
    viewId,
    dateDtoOf(dates.first),
    dateDtoOf(dates.last),
  );

  /// Reports what [elements] spell as [read] gives it, on every keystroke that
  /// changes it and on every date picked from a calendar.
  void _reportText(
    List<PickerElement> elements,
    List<String> Function() read,
    void Function(List<String> dates) report,
  ) {
    var last = read();
    void follow() {
      final now = read();
      if (listEquals(now, last)) return;
      last = now;
      report(now);
    }

    for (final element in elements) {
      element
        ..onTyping(follow)
        ..on('change', (_) => follow())
        ..on('clear', (_) => follow());
    }
  }

  CalendarDto? _calendarOf(JsDate? date) => date == null
      ? null
      : _engine.getBsCalendar(date.year, date.month, date.dayOfMonth).toDto();

  CalendarDto? _calendarOfIso(String iso) => switch (dateOf(iso)) {
    null => null,
    final date =>
      _engine.getBsCalendar(date.year, date.month, date.dayOfMonth).toDto(),
  };

  /// Follows the height of what is shown, an open popover included.
  void _reportHeight([List<PickerElement> elements = const <PickerElement>[]]) {
    late final web.MutationObserver popovers;
    var isWatching = false;

    void report() {
      // A view is measured once before it joins the page, with nothing to say.
      if (!content.isConnected) return;
      if (!isWatching) {
        isWatching = true;
        // Joining the page is what gives an element its shadow tree. A popover
        // opening in there floats over the page without resizing what it
        // belongs to, so it has to be watched for.
        for (final element in elements) {
          if (element.shadowRoot case final shadow?) {
            popovers.observe(
              shadow,
              web.MutationObserverInit(childList: true, subtree: true),
            );
          }
        }
      }

      final box = content.getBoundingClientRect();
      var bottom = box.bottom;
      for (final element in elements) {
        final popover = element.shadowRoot?.querySelector('.popover');
        if (popover != null) {
          final edge = popover.getBoundingClientRect().bottom + _popoverMargin;
          if (edge > bottom) bottom = edge;
        }
      }
      final height = bottom - box.top;
      if (height <= 0) return;
      _hub.onHeightChanged(viewId, height.ceilToDouble());
      _onFirstLayout?.call();
      _onFirstLayout = null;
    }

    popovers = web.MutationObserver(
      ((JSObject _, JSObject _) => report()).toJS,
    );
    web.ResizeObserver(
      ((JSObject _, JSObject _) => report()).toJS,
    ).observe(content);
  }

  /// Whether [event] landed on something inside the element that scrolls.
  bool _isOnScroller(web.Event event) {
    for (final target in event.composedPath().toDart) {
      if (target.strictEquals(host).toDart) return false;
      if (!target.isA<web.Element>()) continue;
      final element = target as web.Element;
      final overflow = web.window.getComputedStyle(element).overflowY;
      if ((overflow == 'auto' || overflow == 'scroll') &&
          element.scrollHeight > element.clientHeight) {
        return true;
      }
    }
    return false;
  }
}

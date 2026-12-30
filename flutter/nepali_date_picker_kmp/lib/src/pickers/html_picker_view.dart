// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Joins the two focus systems around one picker element: Flutter's, which
/// sees every key press first, and the browser's, which decides what inside
/// the element acts on it.
///
/// The widget and the element each hold one end, looked up by view id.
class PickerFocusLink {
  PickerFocusLink._();

  static final Map<int, PickerFocusLink> _links = <int, PickerFocusLink>{};

  static PickerFocusLink of(int viewId) =>
      _links.putIfAbsent(viewId, PickerFocusLink._);

  static void release(int viewId) => _links.remove(viewId);

  /// The widget's end.
  FocusNode? node;

  /// Moves the browser's focus to the element's first control, or its last.
  void Function({required bool last})? enter;

  /// Takes the browser's focus away from the element.
  void Function()? leave;

  /// Whether the browser's focus is inside the element.
  bool get isInside => _isInside;
  bool _isInside = false;

  /// The browser's focus moved into the element or out of it.
  void browserMoved({required bool inside}) {
    if (inside == _isInside) return;
    _isInside = inside;
    if (inside) {
      node?.requestFocus();
    } else {
      node?.unfocus();
    }
  }

  /// Tab went past the element's last control, or Shift and Tab before its
  /// first, so the focus belongs to the next widget over.
  void tabbedPast({required bool forward}) {
    _isInside = false;
    if (forward) {
      node?.nextFocus();
    } else {
      node?.previousFocus();
    }
  }
}

/// Hosts one picker element and takes part in Flutter's focus order for it.
///
/// Tab reaches the picker as one more widget and then moves through its own
/// controls. While the browser's focus is inside, keys are left to the
/// element, so arrows move through its days and typing reaches its fields.
class HtmlPickerView extends StatefulWidget {
  const HtmlPickerView({
    super.key,
    required this.viewType,
    required this.creationParams,
    required this.onViewCreated,
  });

  final String viewType;
  final Map<String, Object?> creationParams;
  final PlatformViewCreatedCallback onViewCreated;

  @override
  State<HtmlPickerView> createState() => _HtmlPickerViewState();
}

class _HtmlPickerViewState extends State<HtmlPickerView> {
  final FocusNode _node = FocusNode(
    debugLabel: 'Nepali picker element',
    onKeyEvent: (_, _) => KeyEventResult.skipRemainingHandlers,
  );
  int? _viewId;

  PickerFocusLink? get _link => switch (_viewId) {
    null => null,
    final id => PickerFocusLink.of(id),
  };

  void _onViewCreated(int id) {
    _viewId = id;
    PickerFocusLink.of(id).node = _node;
    widget.onViewCreated(id);
  }

  void _onFocusChange(bool focused) {
    final link = _link;
    if (link == null || focused == link.isInside) return;
    if (focused) {
      link.enter?.call(last: HardwareKeyboard.instance.isShiftPressed);
    } else {
      link.leave?.call();
    }
  }

  @override
  void dispose() {
    final id = _viewId;
    if (id != null) PickerFocusLink.release(id);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    onFocusChange: _onFocusChange,
    // The view brings a focus node of its own, which would be a second stop.
    descendantsAreFocusable: false,
    // The element speaks for itself. A node standing for it would be given the
    // browser's focus in its place while assistive technology is on.
    includeSemantics: false,
    child: HtmlElementView(
      viewType: widget.viewType,
      creationParams: widget.creationParams,
      onPlatformViewCreated: _onViewCreated,
    ),
  );
}

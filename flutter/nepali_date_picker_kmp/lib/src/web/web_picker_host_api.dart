// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../messages.g.dart';
import 'element_spec.dart';
import 'js_mapping.dart';
import 'picker_element.dart';
import 'picker_library.dart';
import 'picker_params.dart';

/// How much rounder the dialog element is than the radius it is given.
const double _dialogRadiusStep = 4;

/// The modal pickers and the shared colours on the web.
///
/// A dialog is an element of the page above the Flutter view, which can be
/// neither clicked nor tabbed into until it closes.
class WebPickerHostApi implements PickerHostApi {
  // The generated class names its channel fields this way.
  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';

  @override
  Future<CalendarDto?> showDatePickerDialog(DialogConfigDto config) =>
      _show(config, fullscreen: false);

  @override
  Future<CalendarDto?> showFullScreenDatePickerDialog(DialogConfigDto config) =>
      _show(config, fullscreen: true);

  @override
  Future<void> applyAppearance(AppearanceDto appearance) async =>
      PickerTheme.apply(appearance);

  @override
  Future<void> resetAppearance() async => PickerTheme.apply(null);

  Future<CalendarDto?> _show(
    DialogConfigDto config, {
    required bool fullscreen,
  }) async {
    final engine = await PickerLibrary.load();
    final dialog = PickerElement(
      dialogElement(
        PickerParams.ofDialog(config),
        EngineCalendar(engine),
        confirmText: config.confirmText,
        dismissText: config.dismissText,
        title: config.title,
        fullscreen: fullscreen,
      ),
    );
    if (!fullscreen) {
      dialog.style.setProperty(
        '--ndp-radius',
        '${config.cornerRadius - _dialogRadiusStep}px',
      );
    }
    PickerTheme.adopt(dialog);

    final picked = Completer<CalendarDto?>();
    dialog
      ..on('change', (detail) {
        final date = (detail! as DateDetail).bs;
        picked.complete(
          engine.getBsCalendar(date.year, date.month, date.dayOfMonth).toDto(),
        );
      })
      ..on('cancel', (_) => picked.complete(null));

    final focused = FocusManager.instance.primaryFocus;
    // Flutter sees every key press first, and a button that still had its focus
    // would answer the Enter meant for the dialog.
    FocusManager.instance.rootScope.requestScopeFocus();
    final covered = _coverPage();
    web.document.body!.append(dialog);
    dialog.show();
    try {
      return await picked.future;
    } finally {
      dialog.remove();
      for (final element in covered) {
        element.inert = false;
      }
      focused?.requestFocus();
    }
  }

  /// Makes everything on the page inert and returns what was not already.
  static List<web.HTMLElement> _coverPage() {
    final children = web.document.body!.children;
    final covered = <web.HTMLElement>[];
    for (var index = 0; index < children.length; index += 1) {
      final child = children.item(index)!;
      if (!child.isA<web.HTMLElement>()) continue;
      if ((child as web.HTMLElement).inert) continue;
      child.inert = true;
      covered.add(child);
    }
    return covered;
  }
}

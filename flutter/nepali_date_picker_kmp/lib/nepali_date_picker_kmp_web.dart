// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

/// The web implementation of the plugin, which Flutter registers by itself in
/// a web build.
///
/// An app never imports this library: `nepali_date_picker_kmp.dart` is the
/// whole API on every platform.
library;

import 'dart:ui_web' as ui_web;

import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'src/bridge.dart' as bridge;
import 'src/pickers/platform_picker_view.dart';
import 'src/web/web_engine_api.dart';
import 'src/web/web_picker_host_api.dart';
import 'src/web/web_picker_view.dart';

/// Puts the web implementation behind the plugin's API.
abstract final class NepaliDatePickerKmpWeb {
  /// Called by the registrant Flutter generates for a web build.
  static void registerWith(Registrar registrar) {
    bridge.engineApi = WebEngineApi();
    bridge.pickerHostApi = WebPickerHostApi();
    ui_web.platformViewRegistry.registerViewFactory(
      nepaliPickerViewType,
      createWebPickerView,
    );
  }
}

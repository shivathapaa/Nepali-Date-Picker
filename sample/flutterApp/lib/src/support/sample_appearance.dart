// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

import 'sample_palettes.dart';

/// The palette and brightness the whole showcase is drawn in.
class SampleAppearance extends ChangeNotifier {
  SamplePalette _palette = SamplePalette.standard;
  NepaliPickerBrightness _brightness = NepaliPickerBrightness.system;

  SamplePalette get palette => _palette;

  NepaliPickerBrightness get brightness => _brightness;

  /// Changes what is given and leaves the rest as it is.
  void select({SamplePalette? palette, NepaliPickerBrightness? brightness}) {
    _palette = palette ?? _palette;
    _brightness = brightness ?? _brightness;
    notifyListeners();
  }
}

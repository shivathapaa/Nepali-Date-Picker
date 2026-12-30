// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'messages.g.dart';

/// The live clients every facade routes through: the pigeon ones on Android
/// and iOS, and the ones the web implementation puts in their place when it
/// registers. Mutable and unexported, so unit tests can substitute fakes.
EngineApi engineApi = EngineApi();
PickerHostApi pickerHostApi = PickerHostApi();

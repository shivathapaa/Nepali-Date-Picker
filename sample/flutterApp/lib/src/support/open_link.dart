// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

export 'open_link_native.dart'
    if (dart.library.js_interop) 'open_link_web.dart';

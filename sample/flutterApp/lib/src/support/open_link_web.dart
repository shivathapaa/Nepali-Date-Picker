// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:web/web.dart' as web;

/// Whether the app can open a web page. Only a browser does.
const bool followsLinks = true;

/// Opens [link] in a new tab.
void openLink(Uri link) => web.window.open('$link', '_blank', 'noopener');

// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// The host side of an integration test in a browser, which `flutter test`
// cannot run by itself:
//   chromedriver --port=4444 &
//   flutter drive -d web-server --browser-name=chrome \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/web_picker_test.dart

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();

// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

/// An `0xAARRGGBB` colour as CSS writes it, `#rrggbb`, with its alpha after it
/// when the colour is not opaque.
String cssColor(int argb) {
  String hex(int value, int digits) =>
      value.toRadixString(16).padLeft(digits, '0');
  final alpha = (argb >> 24) & 0xFF;
  final opaque = '#${hex(argb & 0xFFFFFF, 6)}';
  return alpha == 0xFF ? opaque : '$opaque${hex(alpha, 2)}';
}

// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import '../messages.g.dart';
import 'css_color.dart';

/// The attribute that marks an element the plugin put on the page, which the
/// theme's rules match.
const String themedAttribute = 'data-nepali-picker';

/// The Material colours the elements draw with, in one brightness.
class _Palette {
  const _Palette({
    required this.primary,
    required this.onPrimary,
    required this.secondaryContainer,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.error,
    required this.secondary,
    required this.tertiary,
    required this.scheme,
  });

  final int primary;
  final int onPrimary;
  final int secondaryContainer;
  final int surface;
  final int onSurface;
  final int onSurfaceVariant;
  final int outline;
  final int error;
  final int secondary;
  final int tertiary;

  /// What the browser draws its own controls for, such as the list of years.
  final String scheme;

  static const _Palette light = _Palette(
    primary: 0xFF6750A4,
    onPrimary: 0xFFFFFFFF,
    secondaryContainer: 0xFFE8DEF8,
    surface: 0xFFFEF7FF,
    onSurface: 0xFF1D1B20,
    onSurfaceVariant: 0xFF49454F,
    outline: 0xFF79747E,
    error: 0xFFB3261E,
    secondary: 0xFF625B71,
    tertiary: 0xFF7D5260,
    scheme: 'light',
  );

  static const _Palette dark = _Palette(
    primary: 0xFFD0BCFF,
    onPrimary: 0xFF381E72,
    secondaryContainer: 0xFF4A4458,
    surface: 0xFF141218,
    onSurface: 0xFFE6E0E9,
    onSurfaceVariant: 0xFFCAC4D0,
    outline: 0xFF938F99,
    error: 0xFFF2B8B5,
    secondary: 0xFFCCC2DC,
    tertiary: 0xFFEFB8C8,
    scheme: 'dark',
  );

  /// The declarations that hand this palette to the elements, with the roles
  /// [appearance] sets in place of Material's own.
  String declarations(AppearanceDto? appearance) {
    String role(int? argb, int fallback) =>
        cssColor(argb == null || argb == 0 ? fallback : argb);
    final accent = role(appearance?.primaryArgb, primary);
    return <String, String>{
      'color-scheme': scheme,
      '--ndp-accent': accent,
      '--ndp-today-ring': accent,
      '--ndp-hover': 'color-mix(in srgb, $accent 14%, transparent)',
      '--ndp-on-accent': role(appearance?.onPrimaryArgb, onPrimary),
      '--ndp-in-range': role(
        appearance?.secondaryContainerArgb,
        secondaryContainer,
      ),
      '--ndp-bg': role(appearance?.surfaceArgb, surface),
      '--ndp-text': role(appearance?.onSurfaceArgb, onSurface),
      '--ndp-muted': role(appearance?.onSurfaceVariantArgb, onSurfaceVariant),
      '--ndp-border': role(appearance?.outlineArgb, outline),
      '--ndp-error': cssColor(error),
      '--ndp-weekly-off': cssColor(error),
      '--ndp-holiday-public': cssColor(error),
      '--ndp-holiday-religious': accent,
      '--ndp-holiday-regional': cssColor(tertiary),
      '--ndp-holiday-observance': cssColor(secondary),
    }.entries.map((entry) => '${entry.key}:${entry.value};').join();
  }
}

/// The stylesheet every element of the plugin takes its colours from.
///
/// It follows the device's light or dark setting unless [appearance] pins one,
/// and holds Material's own colours until [appearance] replaces them.
String themeCss(AppearanceDto? appearance) {
  const selector = '[$themedAttribute]';
  final light = '$selector{${_Palette.light.declarations(appearance)}}';
  final dark = '$selector{${_Palette.dark.declarations(appearance)}}';
  return switch (appearance?.brightness) {
    BrightnessDto.light => light,
    BrightnessDto.dark => dark,
    _ => '$light@media (prefers-color-scheme: dark){$dark}',
  };
}

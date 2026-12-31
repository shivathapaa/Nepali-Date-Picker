// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

import 'src/showcase_router.dart';
import 'src/support/sample_appearance.dart';
import 'src/support/sample_palettes.dart';

void main() {
  runApp(const NepaliDatePickerExampleApp());
}

/// The Flutter showcase, structured like the Compose and SwiftUI samples:
/// an index grouped into Pickers, Fields, Calendar, Events and Engine, with
/// the shared appearance controls beside it.
class NepaliDatePickerExampleApp extends StatefulWidget {
  const NepaliDatePickerExampleApp({super.key});

  @override
  State<NepaliDatePickerExampleApp> createState() =>
      _NepaliDatePickerExampleAppState();
}

class _NepaliDatePickerExampleAppState extends State<NepaliDatePickerExampleApp>
    with WidgetsBindingObserver {
  final _appearance = SampleAppearance();
  late final _router = ShowcaseRouterDelegate(_appearance);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appearance.addListener(_applyToPickers);
    _applyToPickers();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _appearance.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _applyToPickers();

  void _applyToPickers() {
    applyPaletteToPickers(
      _appearance.palette,
      brightness: _appearance.brightness,
      systemDark:
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _appearance,
    builder: (context, _) => MaterialApp.router(
      title: showcaseTitle,
      theme: _theme(dark: false),
      darkTheme: _theme(dark: true),
      themeMode: switch (_appearance.brightness) {
        NepaliPickerBrightness.system => ThemeMode.system,
        NepaliPickerBrightness.light => ThemeMode.light,
        NepaliPickerBrightness.dark => ThemeMode.dark,
      },
      routeInformationParser: const ShowcaseRouteParser(),
      routerDelegate: _router,
    ),
  );

  ThemeData _theme({required bool dark}) => ThemeData(
    colorScheme: colorSchemeFor(_appearance.palette, dark: dark),
    // A browser gives Flutter no Devanagari font of its own to draw with.
    fontFamily: kIsWeb ? 'Roboto' : null,
    fontFamilyFallback: kIsWeb ? const ['Roboto', 'NotoSansDevanagari'] : null,
  );
}

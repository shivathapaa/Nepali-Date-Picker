// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_flutter_sample/main.dart';
import 'package:nepali_date_picker_flutter_sample/src/home_screen.dart';
import 'package:nepali_date_picker_flutter_sample/src/overview_screen.dart';
import 'package:nepali_date_picker_flutter_sample/src/showcase_screens.dart';

/// Pins what a visitor of the showcase relies on: every screen has an address
/// of its own, Back returns to the index, and a wide window keeps the index
/// beside the demo.
void main() {
  final screens = [for (final (_, screens) in showcaseSections) ...screens];

  Future<void> open(
    WidgetTester tester, {
    String at = '/',
    Size size = const Size(400, 800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.defaultRouteNameTestValue = at;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const NepaliDatePickerExampleApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  test('every screen has its own address and a source file that exists', () {
    expect({
      for (final screen in screens) screen.path,
    }, hasLength(screens.length));
    for (final screen in screens) {
      expect(
        File('lib/src/screens/${screen.file}').existsSync(),
        isTrue,
        reason: screen.file,
      );
      expect(screenAt(screen.path), same(screen));
    }
  });

  testWidgets('an address opens its screen with the index behind it', (
    tester,
  ) async {
    await open(tester, at: '/dialogs');
    expect(find.text('Open full-screen dialog'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Open full-screen dialog'), findsNothing);
  });

  testWidgets('an unknown address opens the index', (tester) async {
    await open(tester, at: '/nowhere');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the system back button leaves a screen, then the app', (
    tester,
  ) async {
    await open(tester, at: '/dialogs');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isFalse);
  });

  testWidgets('a wide window lists every screen beside the start page', (
    tester,
  ) async {
    await open(tester, size: const Size(1280, 1400));
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.text('flutter pub add nepali_date_picker_kmp'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Dialogs'));
    await tester.pumpAndSettle();
    expect(find.text('Open full-screen dialog'), findsOneWidget);
    expect(find.byType(IndexPane), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.widgetWithText(ListTile, 'Start'));
    await tester.pumpAndSettle();
    expect(find.byType(OverviewScreen), findsOneWidget);
  });

  testWidgets('a screen keeps its state when the window changes shape', (
    tester,
  ) async {
    await open(tester, at: '/customization', size: const Size(1280, 1400));
    await tester.tap(find.widgetWithText(ChoiceChip, 'full'));
    await tester.pump();

    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'full'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('the install command copies itself', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await open(tester, size: const Size(1280, 1400));
    await tester.tap(find.byTooltip('Copy the command'));
    await tester.pump();
    expect(copied, 'flutter pub add nepali_date_picker_kmp');
    expect(find.byTooltip('Copied'), findsOneWidget);
  });
}

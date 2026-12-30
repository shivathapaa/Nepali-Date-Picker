// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_date_picker_kmp/src/pickers/html_picker_view.dart';

/// Pins how the browser's focus inside a picker element moves Flutter's.
void main() {
  late PickerFocusLink link;
  late List<FocusNode> nodes;

  setUp(() {
    link = PickerFocusLink.of(1);
    nodes = <FocusNode>[for (var i = 0; i < 3; i += 1) FocusNode()];
  });

  tearDown(() {
    PickerFocusLink.release(1);
    for (final node in nodes) {
      node.dispose();
    }
  });

  /// A widget before the picker, the picker, and one after it.
  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            for (final node in nodes)
              Focus(
                focusNode: node,
                child: const SizedBox(width: 10, height: 10),
              ),
          ],
        ),
      ),
    );
    link.node = nodes[1];
  }

  testWidgets('the picker holds the focus while the browser is in it', (
    tester,
  ) async {
    await pump(tester);

    link.browserMoved(inside: true);
    await tester.pump();
    expect(link.isInside, isTrue);
    expect(nodes[1].hasPrimaryFocus, isTrue);

    link.browserMoved(inside: false);
    await tester.pump();
    expect(link.isInside, isFalse);
    expect(nodes[1].hasFocus, isFalse);
  });

  testWidgets('tabbing past either end reaches the widget over there', (
    tester,
  ) async {
    await pump(tester);

    link.browserMoved(inside: true);
    await tester.pump();
    link.tabbedPast(forward: true);
    await tester.pump();
    expect(nodes[2].hasPrimaryFocus, isTrue);
    expect(link.isInside, isFalse);

    link.browserMoved(inside: true);
    await tester.pump();
    link.tabbedPast(forward: false);
    await tester.pump();
    expect(nodes[0].hasPrimaryFocus, isTrue);
  });

  test('each view has a link of its own, gone once it is released', () {
    expect(PickerFocusLink.of(1), same(link));
    expect(PickerFocusLink.of(2), isNot(same(link)));
    PickerFocusLink.release(2);
    PickerFocusLink.release(1);
    expect(PickerFocusLink.of(1), isNot(same(link)));
  });
}

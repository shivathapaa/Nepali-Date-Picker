// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// Uses the pickers in a page the way a user does and checks what the widgets
// make of it. Runs in a browser only; `test_driver/integration_test.dart`
// says how.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';
import 'package:web/web.dart' as web;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps until [find] gives an answer, since the first picker on a page
  /// waits for its module to load. [what] names it for when it never does.
  Future<T> eventually<T extends Object>(
    WidgetTester tester,
    String what,
    T? Function() find,
  ) async {
    for (var attempt = 0; attempt < 100; attempt += 1) {
      if (find() case final found?) return found;
      await tester.pump(const Duration(milliseconds: 100));
    }
    throw TestFailure('$what did not happen in time');
  }

  web.ShadowRoot? shadowOf(String tag) =>
      web.document.querySelector(tag)?.shadowRoot;

  /// The control in the element [tag] that [matches].
  Future<web.HTMLElement> control(
    WidgetTester tester,
    String tag,
    String selector,
    bool Function(web.HTMLElement element) matches,
  ) => eventually(tester, 'finding $selector in <$tag>', () {
    final found = shadowOf(tag)?.querySelectorAll(selector);
    for (var index = 0; index < (found?.length ?? 0); index += 1) {
      final element = found!.item(index)! as web.HTMLElement;
      if (matches(element)) return element;
    }
    return null;
  });

  bool Function(web.HTMLElement) reads(String text) =>
      (element) => element.textContent!.trim() == text;

  Future<void> show(WidgetTester tester, Widget picker) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(children: <Widget>[picker, const Text('Below')]),
      ),
    ),
  );

  testWidgets('a clicked day comes back as the whole date', (tester) async {
    final picked = <NepaliDate?>[];
    await show(
      tester,
      NepaliDatePicker(
        initialSelectedDate: const SimpleDate(2082, 6, 4),
        selectableDates: const NepaliSelectableDates(
          minDate: SimpleDate(2082, 6, 4),
          includeMinDate: true,
        ),
        onDateSelected: picked.add,
      ),
    );

    // Before the first day that can be chosen, so nothing comes of it.
    (await control(tester, 'nepali-date-picker', '.day', reads('2'))).click();
    (await control(tester, 'nepali-date-picker', '.day', reads('10'))).click();
    await tester.pump();

    final expected = await NepaliDateConverter.bsCalendar(2082, 6, 10);
    expect(picked, <NepaliDate>[expected]);
  });

  testWidgets('a widget is as tall as the picker in it', (tester) async {
    await show(
      tester,
      NepaliDatePickerDocked(label: 'Joined', onDateSelected: (_) {}),
    );
    Future<void> becomes(String what, bool Function(double height) matches) =>
        eventually(tester, what, () {
          final height = tester
              .getSize(find.byType(NepaliDatePickerDocked))
              .height;
          return matches(height) ? true : null;
        });

    final button = await control(
      tester,
      'nepali-date-picker-docked',
      '.icon-button',
      (_) => true,
    );
    await becomes('shrinking to the field', (height) => height < 60);
    button.click();
    await becomes('growing with the calendar', (height) => height > 300);
    button.click();
    await becomes('shrinking back', (height) => height < 60);
  });

  testWidgets('a field reports what is typed as it is typed', (tester) async {
    final typed = <SimpleDate?>[];
    await show(
      tester,
      NepaliDateField(
        dateFormat: DatePattern.ddSlashMmSlashYyyy,
        onValueChanged: typed.add,
      ),
    );
    final input = await control(
      tester,
      'nepali-date-field',
      'input',
      (_) => true,
    ) as web.HTMLInputElement;

    for (final text in <String>['04/06', '04/06/2082', '']) {
      input
        ..value = text
        ..dispatchEvent(
          web.InputEvent(
            'input',
            web.InputEventInit(bubbles: true, composed: true),
          ),
        );
      await tester.pump();
    }

    expect(typed, <SimpleDate?>[const SimpleDate(2082, 6, 4), null]);
  });

  testWidgets('a dialog completes with its date or with nothing', (
    tester,
  ) async {
    const dialog = 'nepali-date-picker-dialog';
    await show(tester, const SizedBox());

    final confirmed = showNepaliDatePickerDialog(
      initialSelectedDate: const SimpleDate(2082, 6, 4),
      confirmText: 'Book',
    );
    (await control(tester, dialog, '.day', reads('9'))).click();
    (await control(tester, dialog, '.actions button', reads('Book'))).click();
    expect((await confirmed)?.dayOfMonth, 9);
    expect(web.document.querySelector(dialog), isNull);

    final dismissed = showNepaliDatePickerFullScreenDialog();
    (await control(tester, dialog, '.actions button', reads('Cancel'))).click();
    expect(await dismissed, isNull);
    expect(web.document.querySelector(dialog), isNull);
  });

  testWidgets('an applied colour repaints a picker on screen', (tester) async {
    await show(
      tester,
      NepaliDatePicker(
        initialSelectedDate: const SimpleDate(2082, 6, 4),
        onDateSelected: (_) {},
      ),
    );
    final selected = await control(
      tester,
      'nepali-date-picker',
      '.day.selected',
      (_) => true,
    );
    String background() =>
        web.window.getComputedStyle(selected).backgroundColor;

    final original = background();
    NepaliPickerAppearance.primary = const Color(0xFF006E1C);
    await NepaliPickerAppearance.apply();
    expect(background(), 'rgb(0, 110, 28)');
    await NepaliPickerAppearance.reset();
    expect(background(), original);
  });
}

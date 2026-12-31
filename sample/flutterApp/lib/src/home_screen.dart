// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// The index of the showcase: the whole screen on a phone, a pane beside the
// demo in a wide window. Both list the same sections in the same order.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

import 'showcase_router.dart';
import 'showcase_screens.dart';
import 'support/appearance_menu.dart';
import 'support/demo_section.dart';
import 'support/link_button.dart';
import 'support/sample_appearance.dart';
import 'support/sample_defaults.dart';

/// The index of a narrow window, with today's date above it.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.appearance, required this.onOpen});

  final SampleAppearance appearance;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Nepali Date Picker'),
      actions: [AppearanceMenu(appearance: appearance)],
    ),
    body: ListView(
      children: [
        const _TodayReadout(),
        for (final (header, screens) in showcaseSections) ...[
          _SectionHeader(header),
          for (final screen in screens)
            ListTile(
              title: Text(screen.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onOpen(screen.path),
            ),
        ],
        if (followsLinks) ...[
          const _SectionHeader('Project'),
          for (final (label, url) in projectLinks) LinkTile(label, url),
        ],
        const SizedBox(height: 16),
      ],
    ),
  );
}

/// The index of a wide window: the appearance controls, then every screen with
/// the open one marked.
class IndexPane extends StatelessWidget {
  const IndexPane({
    super.key,
    required this.appearance,
    required this.current,
    required this.onOpen,
  });

  final SampleAppearance appearance;

  /// The address of the open screen.
  final String current;

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 20),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Nepali Date Picker',
                style: theme.textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: AppearanceControls(appearance: appearance),
            ),
            _entry(theme, startPath, 'Start'),
            for (final (header, screens) in showcaseSections) ...[
              _SectionHeader(header),
              for (final screen in screens)
                _entry(theme, screen.path, screen.title),
            ],
          ],
        ),
      ),
    );
  }

  Widget _entry(ThemeData theme, String path, String title) => ListTile(
    dense: true,
    visualDensity: VisualDensity.compact,
    shape: const StadiumBorder(),
    selected: path == current,
    selectedColor: theme.colorScheme.onSecondaryContainer,
    selectedTileColor: theme.colorScheme.secondaryContainer,
    title: Text(title, style: theme.textTheme.bodyLarge),
    onTap: () => onOpen(path),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// Today in both calendars and both languages, like the SwiftUI index head.
class _TodayReadout extends StatefulWidget {
  const _TodayReadout();

  @override
  State<_TodayReadout> createState() => _TodayReadoutState();
}

class _TodayReadoutState extends State<_TodayReadout> {
  String _bikramSambat = '…';
  String _nepali = '…';
  String _gregorian = '…';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final today = await NepaliDateConverter.todayBs();
      final english = await NepaliDateConverter.formatBsDate(
        today,
        locale: SampleDefaults.englishText,
      );
      final nepali = await NepaliDateConverter.formatBsDate(
        today,
        locale: SampleDefaults.nepaliText,
      );
      final gregorian = await NepaliDateConverter.todayAd();
      if (!mounted) return;
      setState(() {
        _bikramSambat = english;
        _nepali = nepali;
        _gregorian = dateText(gregorian.toSimpleDate());
      });
    } on Exception {
      // Without a platform host, as in a widget test, the readout stays on
      // its placeholders.
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            LabeledValue('Bikram Sambat', _bikramSambat),
            LabeledValue('नेपाली', _nepali),
            LabeledValue('Gregorian', _gregorian),
          ],
        ),
      ),
    ),
  );
}

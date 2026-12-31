// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

import 'showcase_router.dart';
import 'support/demo_section.dart';
import 'support/link_button.dart';
import 'support/sample_defaults.dart';

/// The start page of a wide window: what the package is, how to add it, and a
/// picker whose date is written out in both calendars.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  /// The narrowest pane that sets the text beside the picker.
  static const _twoColumnWidth = 860.0;

  static const _maxWidth = 1040.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final beside = constraints.maxWidth >= _twoColumnWidth;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: beside ? _maxWidth : DemoScreen.contentWidth,
              ),
              child: beside
                  ? const Row(
                      children: [
                        Expanded(child: _Introduction()),
                        SizedBox(width: 56),
                        SizedBox(width: 400, child: _LivePicker()),
                      ],
                    )
                  : const Column(
                      children: [
                        _Introduction(),
                        SizedBox(height: 32),
                        _LivePicker(),
                      ],
                    ),
            ),
          ),
        );
      },
    ),
  );
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(showcaseTitle, style: theme.textTheme.displaySmall),
        ),
        const SizedBox(height: 16),
        Text(
          'Bikram Sambat date pickers and date conversion for Android, iOS '
          'and the web, from one package.',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 24),
        const _InstallCommand(),
        if (followsLinks) ...[
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, url) in projectLinks) LinkButton(label, url),
            ],
          ),
        ],
      ],
    );
  }
}

/// The command that adds the package, with a button that copies it.
class _InstallCommand extends StatefulWidget {
  const _InstallCommand();

  @override
  State<_InstallCommand> createState() => _InstallCommandState();
}

class _InstallCommandState extends State<_InstallCommand> {
  static const _command = 'flutter pub add nepali_date_picker_kmp';

  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(const ClipboardData(text: _command));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SelectableText(
                _command,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(_copied ? Icons.check : Icons.copy_outlined, size: 18),
              tooltip: _copied ? 'Copied' : 'Copy the command',
              onPressed: _copy,
            ),
          ],
        ),
      ),
    );
  }
}

/// A picker and the date it holds, which is today until another is picked.
class _LivePicker extends StatefulWidget {
  const _LivePicker();

  @override
  State<_LivePicker> createState() => _LivePickerState();
}

class _LivePickerState extends State<_LivePicker> {
  SimpleDate? _today;
  String _english = '…';
  String _nepali = '…';
  String _gregorian = '…';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final today = await NepaliDateConverter.todayBs();
      if (!mounted) return;
      setState(() => _today = today.toSimpleDate());
      await _describe(today);
    } on Exception {
      // Without a platform host, as in a widget test, the readout stays on
      // its placeholders.
    }
  }

  Future<void> _describe(NepaliDate date) async {
    final english = await NepaliDateConverter.formatBsDate(
      date,
      locale: SampleDefaults.englishText,
    );
    final nepali = await NepaliDateConverter.formatBsDate(
      date,
      locale: SampleDefaults.nepaliText,
    );
    final gregorian = await NepaliDateConverter.formatAdDate(
      await NepaliDateConverter.convertBsToAd(
        date.year,
        date.month,
        date.dayOfMonth,
      ),
      locale: SampleDefaults.englishText,
    );
    if (!mounted) return;
    setState(() {
      _english = english;
      _nepali = nepali;
      _gregorian = gregorian;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (_today != null)
        NepaliDatePicker(
          initialSelectedDate: _today,
          showEnglishDate: true,
          showCalendarSystemToggle: true,
          onDateSelected: (date) {
            if (date != null) _describe(date);
          },
        ),
      const SizedBox(height: 12),
      LabeledValue('Bikram Sambat', _english),
      LabeledValue('नेपाली', _nepali),
      LabeledValue('Gregorian', _gregorian),
    ],
  );
}

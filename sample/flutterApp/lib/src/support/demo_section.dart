// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// The titled demo block and the labelled readout every screen is built from,
// matching the DemoSection and LabeledValue conventions of the Compose and
// SwiftUI showcases.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../showcase_screens.dart';
import 'link_button.dart';

/// One demo: a headline, a one-sentence subtitle, and the content below a
/// divider, on its own card.
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// One label and its computed value, monospaced on the trailing side.
class LabeledValue extends StatelessWidget {
  const LabeledValue(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}

/// One choice out of a few, laid out in place and wrapping onto more lines.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;

  /// Each choice and what it is called.
  final List<(T, String)> options;

  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Wrap(spacing: 8, runSpacing: 4, children: [
          for (final (option, label) in options)
            ChoiceChip(
              label: Text(label),
              selected: option == value,
              onSelected: (_) => onChanged(option),
            ),
        ]),
      );
}

/// The "Selected" line under a picker demo.
class SelectionSummary extends StatelessWidget {
  const SelectionSummary(this.value, {super.key, this.label = 'Selected'});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => LabeledValue(label, value);
}

/// A screen body: a scrolling column of demo sections, centred once the window
/// is wider than the column.
class DemoScreen extends StatelessWidget {
  const DemoScreen({super.key, required this.title, required this.children});

  /// The widest a column of demos grows.
  static const contentWidth = 720.0;

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screen = CurrentScreen.maybeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (followsLinks && screen != null) SourceButton(screen.file),
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final side = math.max(12.0, (constraints.maxWidth - contentWidth) / 2);
        return ListView(
          padding: EdgeInsets.fromLTRB(side, 16, side, 24),
          children: children,
        );
      }),
    );
  }
}

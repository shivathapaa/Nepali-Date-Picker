// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

// The appearance controls: brightness and palette, in the same order and with
// the same labels and swatches as the Compose and SwiftUI menus.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_kmp/nepali_date_picker_kmp.dart';

import 'sample_appearance.dart';
import 'sample_palettes.dart';

String _brightnessName(NepaliPickerBrightness brightness) =>
    switch (brightness) {
      NepaliPickerBrightness.system => 'System',
      NepaliPickerBrightness.light => 'Light',
      NepaliPickerBrightness.dark => 'Dark',
    };

/// The controls behind an app-bar button.
class AppearanceMenu extends StatelessWidget {
  const AppearanceMenu({super.key, required this.appearance});

  final SampleAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<Object>(
      icon: const Icon(Icons.palette_outlined),
      tooltip: 'Appearance',
      onSelected: (choice) {
        if (choice is NepaliPickerBrightness) {
          appearance.select(brightness: choice);
        }
        if (choice is SamplePalette) appearance.select(palette: choice);
      },
      itemBuilder: (context) => [
        _sectionLabel(theme, 'BRIGHTNESS'),
        for (final choice in NepaliPickerBrightness.values)
          _choice(
            value: choice,
            label: _brightnessName(choice),
            selected: choice == appearance.brightness,
          ),
        const PopupMenuDivider(),
        _sectionLabel(theme, 'PALETTE'),
        for (final choice in SamplePalette.values)
          _choice(
            value: choice,
            label: choice.label,
            selected: choice == appearance.palette,
            swatch: _swatch(theme, choice),
            swatchBorder: theme.colorScheme.outlineVariant,
          ),
      ],
    );
  }

  PopupMenuEntry<Object> _sectionLabel(ThemeData theme, String text) =>
      PopupMenuItem<Object>(
        enabled: false,
        height: 32,
        child: Text(text, style: theme.textTheme.labelSmall),
      );

  PopupMenuEntry<Object> _choice({
    required Object value,
    required String label,
    required bool selected,
    Color? swatch,
    Color? swatchBorder,
  }) => PopupMenuItem<Object>(
    value: value,
    child: Row(
      children: [
        if (swatch != null) ...[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: swatch,
              shape: BoxShape.circle,
              border: Border.all(color: swatchBorder!, width: 1),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(child: Text(label)),
        if (selected) const Icon(Icons.check, size: 18),
        if (!selected) const SizedBox(width: 18),
      ],
    ),
  );
}

/// The colour a palette would give the buttons in the current brightness.
Color _swatch(ThemeData theme, SamplePalette palette) =>
    Color(palette.roles(dark: theme.brightness == Brightness.dark).primary);

/// The same controls laid out in place, for the index of a wide window.
class AppearanceControls extends StatelessWidget {
  const AppearanceControls({super.key, required this.appearance});

  final SampleAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<NepaliPickerBrightness>(
          showSelectedIcon: false,
          segments: [
            for (final brightness in NepaliPickerBrightness.values)
              ButtonSegment(
                value: brightness,
                label: Text(_brightnessName(brightness)),
              ),
          ],
          selected: {appearance.brightness},
          onSelectionChanged: (choice) =>
              appearance.select(brightness: choice.first),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final palette in SamplePalette.values)
              IconButton(
                isSelected: palette == appearance.palette,
                tooltip: '${palette.label} palette',
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  fixedSize: const Size.square(_swatchTarget),
                  minimumSize: const Size.square(_swatchTarget),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(Icons.circle, color: _swatch(theme, palette)),
                selectedIcon: Icon(
                  Icons.check_circle,
                  color: _swatch(theme, palette),
                ),
                onPressed: () => appearance.select(palette: palette),
              ),
          ],
        ),
      ],
    );
  }

  static const _swatchTarget = 36.0;
}

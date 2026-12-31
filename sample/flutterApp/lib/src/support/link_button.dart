// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

import 'open_link.dart';

export 'open_link.dart' show followsLinks;

const _repository = 'https://github.com/shivathapaa/Nepali-Date-Picker';

/// Where to go from the showcase.
const projectLinks = <(String, String)>[
  ('Package on pub.dev', 'https://pub.dev/packages/nepali_date_picker_kmp'),
  ('Read the guide', '$_repository/blob/main/README-flutter.md'),
  ('Source on GitHub', _repository),
];

/// The page showing the code of a screen in `lib/src/screens`.
String sourceOf(String file) =>
    '$_repository/blob/main/sample/flutterApp/lib/src/screens/$file';

/// A button that opens a web page, announced as a link.
class LinkButton extends StatelessWidget {
  const LinkButton(this.label, this.url, {super.key});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) => _Link(
    label: label,
    url: url,
    child: OutlinedButton(
      onPressed: () => openLink(Uri.parse(url)),
      child: Text(label),
    ),
  );
}

/// A list row that opens a web page, announced as a link.
class LinkTile extends StatelessWidget {
  const LinkTile(this.label, this.url, {super.key});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) => _Link(
    label: label,
    url: url,
    child: ListTile(
      title: Text(label),
      trailing: const Icon(Icons.open_in_new, size: 20),
      onTap: () => openLink(Uri.parse(url)),
    ),
  );
}

/// The app-bar button that opens the code of the screen it is on.
class SourceButton extends StatelessWidget {
  const SourceButton(this.file, {super.key});

  final String file;

  @override
  Widget build(BuildContext context) => _Link(
    label: 'View the code of this screen',
    url: sourceOf(file),
    child: IconButton(
      icon: const Icon(Icons.code),
      tooltip: 'View the code of this screen',
      onPressed: () => openLink(Uri.parse(sourceOf(file))),
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.url, required this.child});

  final String label;
  final String url;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    link: true,
    linkUrl: Uri.parse(url),
    label: label,
    onTap: () => openLink(Uri.parse(url)),
    excludeSemantics: true,
    child: child,
  );
}

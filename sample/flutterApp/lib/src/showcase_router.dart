// Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
// Use of this source code is governed by the MPL 2.0 license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';
import 'overview_screen.dart';
import 'showcase_screens.dart';
import 'support/sample_appearance.dart';

/// The app's name, which is also a browser tab's title on the start page.
const showcaseTitle = 'Nepali Date Picker for Flutter';

/// The address of the start page.
const startPath = '/';

/// The narrowest window that shows the index beside a screen instead of before
/// it.
const _twoPaneWidth = 840.0;

const _indexWidth = 288.0;

/// Reads a screen's address and writes it back. An address with no screen
/// behind it opens the start page.
class ShowcaseRouteParser extends RouteInformationParser<String> {
  const ShowcaseRouteParser();

  @override
  Future<String> parseRouteInformation(RouteInformation routeInformation) {
    final path = routeInformation.uri.path;
    return SynchronousFuture(screenAt(path) == null ? startPath : path);
  }

  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri.parse(configuration));
}

/// Shows the screen at the current address: on top of the index in a narrow
/// window, beside it in a wide one. A screen keeps its state when the window
/// crosses from one to the other.
class ShowcaseRouterDelegate extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  ShowcaseRouterDelegate(this._appearance);

  final SampleAppearance _appearance;
  String _path = startPath;

  @override
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  String get currentConfiguration => _path;

  @override
  Future<void> setNewRoutePath(String configuration) {
    open(configuration);
    return SynchronousFuture(null);
  }

  void open(String path) {
    if (path == _path) return;
    _path = path;
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final screen = screenAt(_path);
    return Title(
      title: screen == null
          ? showcaseTitle
          : '${screen.title} | $showcaseTitle',
      color: Theme.of(context).colorScheme.primary,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _twoPaneWidth;
          final navigator = Navigator(
            key: navigatorKey,
            pages: [
              if (!wide)
                _ShowcasePage(
                  key: const ValueKey(startPath),
                  child: HomeScreen(appearance: _appearance, onOpen: open),
                )
              else if (screen == null)
                const _ShowcasePage(
                  key: ValueKey('overview'),
                  animated: false,
                  child: OverviewScreen(),
                ),
              if (screen != null)
                _ShowcasePage(
                  key: ValueKey(screen.path),
                  animated: !wide,
                  child: CurrentScreen(screen: screen, child: screen.builder()),
                ),
            ],
            onDidRemovePage: (page) {
              if (page.key == ValueKey(_path)) open(startPath);
            },
          );
          if (!wide) return navigator;
          // The index is outside the navigator, so its tooltips need an overlay,
          // and the scope keeps the first entry from looking focused on arrival.
          return Overlay.wrap(
            child: FocusScope(
              autofocus: true,
              child: Row(
                children: [
                  SizedBox(
                    width: _indexWidth,
                    child: IndexPane(
                      appearance: _appearance,
                      current: _path,
                      onOpen: open,
                    ),
                  ),
                  Expanded(child: navigator),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A page that slides in the platform's way, or appears at once beside the
/// index.
class _ShowcasePage extends Page<void> {
  const _ShowcasePage({
    required super.key,
    required this.child,
    this.animated = true,
  });

  final Widget child;
  final bool animated;

  @override
  Route<void> createRoute(BuildContext context) => animated
      ? MaterialPageRoute<void>(settings: this, builder: _content)
      : PageRouteBuilder<void>(
          settings: this,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => _content(context),
        );

  static Widget _content(BuildContext context) =>
      (ModalRoute.settingsOf(context)! as _ShowcasePage).child;
}

import 'package:flutter/material.dart' hide Scaffold;
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import 'main.directories.g.dart';

@widgetbook.App()
void main() {
  runApp(const HotReload());
}

class HotReload extends StatelessWidget {
  const HotReload({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      addons: [FortalThemeAddon()],
      appBuilder: storyHost,
      directories: directories,
    );
  }
}

/// The widgetbook's app builder: each story gets an overlay of its own,
/// inside the page route.
///
/// On the web with semantics on, a panel shown in the router's overlay makes
/// the framework wrap the page route in a new semantics node for as long as
/// the panel shows. The engine moves the route's element into that node,
/// which takes DOM focus from a focused text field: the combobox story
/// dropped every keystroke after the first. Flutter's own Autocomplete does
/// the same under a page-based Navigator. Inside the route, the panel's node
/// joins the route's own and nothing moves.
Widget storyHost(BuildContext context, Widget child) =>
    Overlay.wrap(child: child);

class FortalThemeAddon extends ThemeAddon<ThemeData> {
  FortalThemeAddon()
    : super(
        themes: [
          WidgetbookTheme(
            name: 'light',
            data: ThemeData(
              brightness: .light,
              scaffoldBackgroundColor: Colors.white,
            ),
          ),
          WidgetbookTheme(
            name: 'dark',
            data: ThemeData(
              brightness: .dark,
              scaffoldBackgroundColor: const Color(0xFF111111),
            ),
          ),
        ],
        themeBuilder: (context, theme, child) {
          return Theme(
            data: theme,
            child: FortalTheme(
              mode: theme.brightness == Brightness.dark ? .dark : .light,
              child: ColoredBox(
                color: theme.scaffoldBackgroundColor,
                child: child,
              ),
            ),
          );
        },
      );
}

import 'package:flutter/widgets.dart';

/// Hosts a story on a navigator of its own, for stories that push a route.
///
/// Modal transitions such as the sheet's and the drawer's scrims read
/// `FortalTheme` and its tokens, which the theme addon puts inside the story
/// rather than above the app's navigator. A route pushed on this navigator, with
/// `useRootNavigator: false`, stays under the theme.
Widget storyNavigator(WidgetBuilder builder) => Navigator(
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
);

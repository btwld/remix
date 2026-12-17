import 'package:flutter/widgets.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:remix_catalog/remix_catalog.dart';

import 'stories/stories.dart';
import 'ui/ui.dart';

void main() {
  // Web: `/button?variant=outline` instead of `/#/button?variant=outline`.
  usePathUrlStrategy();
  runApp(const CatalogPlayground());
}

/// The Vanilla catalog: hand-written stories until `remix catalog sync`
/// generates them.
class CatalogPlayground extends StatelessWidget {
  const CatalogPlayground({super.key, this.initialLocation});

  /// Where the catalog opens; tests use it to start on a story.
  final String? initialLocation;

  @override
  Widget build(BuildContext context) {
    return CatalogApp(
      title: 'Vanilla catalog',
      stories: stories,
      initialLocation: initialLocation,
      themeBuilder: (context, brightness, child) => VanillaTheme(
        mode: brightness == Brightness.dark
            ? VanillaThemeMode.dark
            : VanillaThemeMode.light,
        child: child,
      ),
    );
  }
}

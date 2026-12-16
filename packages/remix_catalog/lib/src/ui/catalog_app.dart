import 'package:flutter/widgets.dart';

import '../routing/catalog_router.dart';
import '../domain/models/catalog_story.dart';
import 'core/shell_style.dart';
import 'features/story/views/preview_frame.dart';

/// The catalog application: [stories] behind a go_router router, so each
/// story has its own URL (`/button`).
class CatalogApp extends StatefulWidget {
  const CatalogApp({
    super.key,
    required this.stories,
    this.title = 'Catalog',
    this.initialLocation,
    this.themeBuilder,
  });

  /// Every story, in tree order. Must not be empty; ids must be unique.
  /// Read once: changing the list needs a hot restart.
  final List<CatalogStory> stories;

  /// Window and browser tab title.
  final String title;

  /// Where the catalog opens, such as `/button`. Defaults to the first story.
  final String? initialLocation;

  /// Wraps the canvas in the design system's theme for the brightness picked
  /// in the Preview section, such as
  /// `(context, brightness, child) => VanillaTheme(mode: ..., child: child)`.
  /// Only the canvas gets it; the shell keeps its own look.
  final CatalogThemeBuilder? themeBuilder;

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  // Built once, so the catalog keeps its location and knob values when a
  // parent rebuilds.
  late final _router = buildCatalogRouter(
    widget.stories,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CatalogThemeScope(
      builder: widget.themeBuilder,
      child: WidgetsApp.router(
        routerConfig: _router,
        title: widget.title,
        color: ShellColors.background,
        textStyle: ShellText.body,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

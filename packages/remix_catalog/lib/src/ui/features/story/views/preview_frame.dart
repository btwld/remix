import 'package:flutter/widgets.dart';

import '../../../../domain/models/preview_settings.dart';

/// Wraps the canvas in the design system's theme for [brightness], such as
/// `VanillaTheme(mode: ..., child: child)`.
typedef CatalogThemeBuilder =
    Widget Function(BuildContext context, Brightness brightness, Widget child);

/// Hands the app's [CatalogThemeBuilder] to every canvas below it. The
/// canvas depends on it, so a new builder applies at once.
class CatalogThemeScope extends InheritedWidget {
  const CatalogThemeScope({
    super.key,
    required this.builder,
    required super.child,
  });

  final CatalogThemeBuilder? builder;

  static CatalogThemeBuilder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogThemeScope>()?.builder;

  @override
  bool updateShouldNotify(CatalogThemeScope oldWidget) =>
      oldWidget.builder != builder;
}

/// Puts a story inside the preview wrappers, outermost first: media query
/// (viewport width, text scale, brightness), direction, the design system's
/// theme, and
/// a navigator so popovers, toasts and dialogs open inside the canvas.
class PreviewFrame extends StatelessWidget {
  const PreviewFrame({super.key, required this.settings, required this.child});

  final PreviewSettings settings;
  final Widget child;

  static const _light = Color(0xFFFFFFFF);
  static const _dark = Color(0xFF0F1012);

  @override
  Widget build(BuildContext context) {
    final story = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: settings.viewportWidth),
        child: child,
      ),
    );
    final media = MediaQuery.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: settings.brightness == .light ? _light : _dark,
        borderRadius: .circular(8),
      ),
      child: ClipRRect(
        borderRadius: .circular(8),
        child: MediaQuery(
          data: media.copyWith(
            size: Size(settings.viewportWidth, media.size.height),
            textScaler: TextScaler.linear(settings.textScale),
            platformBrightness: settings.brightness,
          ),
          child: Directionality(
            textDirection: settings.direction,
            child: Builder(
              builder: (context) => _CanvasNavigator(
                child:
                    CatalogThemeScope.of(
                      context,
                    )?.call(context, settings.brightness, story) ??
                    story,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A navigator holding one page that always shows the latest [child].
class _CanvasNavigator extends StatefulWidget {
  const _CanvasNavigator({required this.child});

  final Widget child;

  @override
  State<_CanvasNavigator> createState() => _CanvasNavigatorState();
}

class _CanvasNavigatorState extends State<_CanvasNavigator> {
  late final _child = ValueNotifier<Widget>(widget.child);

  @override
  void didUpdateWidget(_CanvasNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _child.value = widget.child;
  }

  @override
  void dispose() {
    _child.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateInitialRoutes: (navigator, initialRoute) => [
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => ValueListenableBuilder<Widget>(
            valueListenable: _child,
            builder: (context, child, _) => child,
          ),
        ),
      ],
    );
  }
}

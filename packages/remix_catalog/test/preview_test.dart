import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:remix_catalog/remix_catalog.dart';
import 'package:remix_catalog/src/domain/models/knobs.dart';
import 'package:remix_catalog/src/domain/models/preview_settings.dart';
import 'package:remix_catalog/src/ui/features/shell/views/catalog_shell.dart';

/// Reports what the canvas gives a story.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = _Theme.of(context);

    return Text(
      'dir=${Directionality.of(context).name} '
      'scale=${media.textScaler.scale(10) / 10} '
      'theme=${theme?.name}',
    );
  }
}

class _Theme extends InheritedWidget {
  const _Theme({required this.brightness, required super.child});

  final Brightness brightness;

  static Brightness? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Theme>()?.brightness;

  @override
  bool updateShouldNotify(_Theme oldWidget) =>
      brightness != oldWidget.brightness;
}

final _stories = [
  CatalogStory(id: 'probe', name: 'Probe', build: (_, _) => const _Probe()),
  CatalogStory(id: 'other', name: 'Other', build: (_, _) => const _Probe()),
];

Future<void> _pump(WidgetTester tester, {String? at}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CatalogApp(
      stories: _stories,
      initialLocation: at,
      themeBuilder: (context, brightness, child) =>
          _Theme(brightness: brightness, child: child),
    ),
  );
  await tester.pumpAndSettle();
}

String _location(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(CatalogShell)),
).routerDelegate.currentConfiguration.uri.toString();

String _probe(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: find.byType(_Probe), matching: find.byType(Text)),
    )
    .data!;

void main() {
  test('settings round-trip through the URL', () {
    const settings = PreviewSettings(
      textScale: 1.3,
      viewportWidth: 390,
      brightness: Brightness.light,
      direction: TextDirection.rtl,
      panel: CatalogPanel.inspector,
    );

    expect(settings.toQuery(), {
      'scale': '1.3',
      'viewport': '390',
      'theme': 'light',
      'dir': 'rtl',
      'panel': 'inspector',
    });
    expect(PreviewSettings.fromQuery(settings.toQuery()), settings);
    expect(const PreviewSettings().toQuery(), isEmpty);
    expect(
      PreviewSettings.fromQuery({
        'scale': '9',
        'viewport': '10',
        'theme': 'sepia',
        'panel': 'nope',
      }),
      const PreviewSettings(textScale: 2, viewportWidth: 320),
    );
  });

  test('knobs cannot use preview names', () {
    expect(() => KnobRecorder(const {}).toggle('theme'), throwsArgumentError);
  });

  testWidgets('defaults: dark, LTR, 1.0', (tester) async {
    await _pump(tester);

    expect(_probe(tester), startsWith('dir=ltr'));
    expect(_probe(tester), contains('scale=1.0'));
    expect(_probe(tester), endsWith('theme=dark'));
  });

  testWidgets('the panel changes the canvas and the URL', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RTL'));
    await tester.pumpAndSettle();

    expect(_probe(tester), 'dir=rtl scale=1.0 theme=light');
    expect(_location(tester), '/probe?theme=light&dir=rtl');
  });

  testWidgets('a link restores the preview', (tester) async {
    await _pump(tester, at: '/probe?scale=1.3&theme=light&dir=rtl');

    expect(_probe(tester), contains('scale=1.3'));
    expect(_probe(tester), contains('dir=rtl'));
    expect(_probe(tester), endsWith('theme=light'));
  });

  testWidgets('preview settings follow you to another story', (tester) async {
    await _pump(tester, at: '/probe?theme=light');

    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();

    expect(_location(tester), '/other?theme=light');
    expect(_probe(tester), endsWith('theme=light'));
  });

  testWidgets('the canvas has its own navigator for overlays', (tester) async {
    await _pump(tester);

    final storyNavigator = Navigator.of(tester.element(find.byType(_Probe)));
    final rootNavigator = Navigator.of(
      tester.element(find.byType(CatalogShell)),
      rootNavigator: true,
    );
    expect(storyNavigator, isNot(same(rootNavigator)));
  });
}

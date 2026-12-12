import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/src/default/components/menu.dart';
import 'package:registry_source/src/default/components/sidebar_layout.dart';
import 'package:registry_source/src/default/theme/theme_scope.dart';
import 'package:registry_source/src/fortal/components/sidebar_layout.dart';
import 'package:registry_source/src/fortal/theme/theme.dart';
import 'package:registry_source/src/heroui/components/dropdown.dart';
import 'package:registry_source/src/heroui/components/sidebar_layout.dart';
import 'package:registry_source/src/heroui/theme/theme.dart';
import 'package:remix/remix.dart';

const _sidebar = ValueKey('sidebar');

enum _Preset {
  vanilla,
  fortal,
  heroui;

  Widget theme(Widget child) => switch (this) {
    vanilla => VanillaTheme(child: child),
    fortal => FortalTheme(child: child),
    heroui => HeroUiTheme(child: child),
  };

  Widget layout(bool collapsed) {
    const sidebar = SizedBox(key: _sidebar);
    const body = SizedBox();
    return switch (this) {
      vanilla => VanillaSidebarLayout(
        collapsed: collapsed,
        collapsedWidth: 64,
        sidebar: sidebar,
        body: body,
      ),
      fortal => FortalSidebarLayout(
        collapsed: collapsed,
        collapsedWidth: 64,
        sidebar: sidebar,
        body: body,
      ),
      heroui => HeroUiSidebarLayout(
        collapsed: collapsed,
        collapsedWidth: 64,
        sidebar: sidebar,
        body: body,
      ),
    };
  }
}

Widget _host(
  _Preset preset,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, _) =>
      preset.theme(Directionality(textDirection: direction, child: child)),
);

void main() {
  const trigger = RemixMenuTrigger(label: 'Actions');
  const items = [RemixMenuItem(value: 'copy', label: 'Copy')];
  for (final reduce in [false, true]) {
    testWidgets('Vanilla menu hover on the first frame, reduceMotion=$reduce', (
      tester,
    ) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        _host(
          _Preset.vanilla,
          const Center(
            child: VanillaMenu(trigger: trigger, items: items),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await tester.pumpAndSettle();
      final label = find.text('Actions');
      final accent = VanillaTheme.of(tester.element(label)).accent;
      Color? fill() => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(VanillaMenu<String>),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.color)
          .whereType<Color>()
          .firstOrNull;
      expect(fill(), isNot(accent));

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: reduce);
      await mouse.moveTo(tester.getCenter(label));
      await tester.pump();
      expect(fill() == accent, reduce);
      expect(tester.hasRunningAnimations, !reduce);
      await tester.pumpAndSettle();
      expect(fill(), accent);
    });

    testWidgets(
      'HeroUI trigger press on the first frame, reduceMotion=$reduce',
      (tester) async {
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          _host(
            _Preset.heroui,
            const Center(
              child: HeroUiDropdown(trigger: trigger, items: items),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = find.text('Actions');
        double scale() =>
            tester.renderObject(label).getTransformTo(null).entry(0, 0);
        expect(scale(), 1);

        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(reduceMotion: reduce);
        final press = await tester.startGesture(tester.getCenter(label));
        await tester.pump();
        expect(scale(), closeTo(reduce ? .97 : 1, .001));
        expect(tester.hasRunningAnimations, !reduce);
        await tester.pumpAndSettle();
        expect(scale(), closeTo(.97, .001));
        await press.cancel();
      },
    );
  }

  for (final preset in _Preset.values) {
    testWidgets('${preset.name}: rail follows platform reduce motion changes', (
      tester,
    ) async {
      final collapsed = ValueNotifier(false);
      addTearDown(collapsed.dispose);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        _host(
          preset,
          ValueListenableBuilder<bool>(
            valueListenable: collapsed,
            builder: (context, value, _) => preset.layout(value),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_sidebar)).width, 256);
      expect(
        MediaQuery.disableAnimationsOf(tester.element(find.byKey(_sidebar))),
        isFalse,
      );

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pump();
      collapsed.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.getSize(find.byKey(_sidebar)).width, 64);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pump();
      collapsed.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.getSize(find.byKey(_sidebar)).width,
        allOf(greaterThan(64), lessThan(256)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_sidebar)).width, 256);
    });
  }
}

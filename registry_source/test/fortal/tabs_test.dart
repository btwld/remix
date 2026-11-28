import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

class _Tabs extends StatefulWidget {
  const _Tabs({
    this.labels = const ['Account', 'Password', 'Billing'],
    this.disabled = const {},
    this.transitionBuilder = fortalTabViewTransition,
  });

  final List<String> labels;
  final Set<String> disabled;
  final RemixTabViewTransitionBuilder? transitionBuilder;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  late String selected = widget.labels.first;

  @override
  Widget build(BuildContext context) => RemixTabs(
    selectedTabId: selected,
    onChanged: (id) => setState(() => selected = id),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FortalTabBar(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final label in widget.labels)
                FortalTab(
                  tabId: label,
                  label: label,
                  enabled: !widget.disabled.contains(label),
                ),
            ],
          ),
        ),
        for (final label in widget.labels)
          FortalTabView(
            tabId: label,
            transitionBuilder: widget.transitionBuilder,
            child: Text('$label panel'),
          ),
      ],
    ),
  );
}

Future<TabBarSpec> _bar(
  WidgetTester tester, {
  FortalThemeMode? mode,
  bool? highContrast,
}) => resolveInFortalTheme(
  tester,
  (context) => fortalTabBarStyle().build(context).spec,
  accent: .orla,
  mode: mode,
  highContrast: highContrast,
);

Future<TabSpec> _tab(
  WidgetTester tester, {
  Set<WidgetState> states = const {},
  FortalThemeMode? mode,
  FortalAccentColor accent = .orla,
  bool? themeHighContrast,
  bool highContrast = false,
}) => resolveInFortalTheme(
  tester,
  (context) => fortalTabStyle(highContrast: highContrast).build(context).spec,
  states: states,
  accent: accent,
  mode: mode,
  highContrast: themeHighContrast,
);

Future<Color> _token(
  WidgetTester tester,
  ColorToken token, {
  FortalThemeMode? mode,
  FortalAccentColor accent = .orla,
}) => resolveInFortalTheme(tester, token.resolve, accent: accent, mode: mode);

BoxDecoration _decoration(StyleSpec<BoxSpec> box) =>
    box.spec.decoration! as BoxDecoration;

Color _edge(BoxDecoration decoration) =>
    (decoration.border! as Border).top.color;

/// The product of every [Opacity] above [finder].
double _shownOpacity(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)),
    )
    .fold(1.0, (product, opacity) => product * opacity.opacity);

double _shiftOf(WidgetTester tester, Finder finder) => tester
    .widgetList<Transform>(
      find.ancestor(of: finder, matching: find.byType(Transform)),
    )
    .fold(
      0.0,
      (sum, transform) => sum + transform.transform.getTranslation().x,
    );

void main() {
  group('FortalTabBar', () {
    testWidgets('a 42px bar holds 32px pills 4px apart', (tester) async {
      await tester.pumpRemixApp(
        const _Tabs(labels: ['A', 'B', 'C']),
        accent: .orla,
      );
      await tester.pumpAndSettle();

      final bar = tester.getRect(find.byType(RemixTabBar));
      expect(bar.height, 42);

      final tabs = [
        for (final label in ['A', 'B', 'C'])
          tester.getRect(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(RemixTab),
            ),
          ),
      ];
      final spec = (await _bar(tester)).indicator!.spec;
      final margin = spec.margin!.resolve(TextDirection.ltr);
      final pills = [for (final tab in tabs) margin.deflateRect(tab)];

      for (final pill in pills) {
        expect(pill.height, 32);
        expect(pill.width, 88, reason: 'the 88px minimum trigger');
      }
      expect(pills.first.left - bar.left, 5, reason: '1px border + 4px');
      expect(bar.right - pills.last.right, 5);
      expect(pills[1].left - pills[0].right, 4);
      expect(pills[2].left - pills[1].right, 4);
      expect(pills.first.top - bar.top, 5);
    });

    testWidgets('a muted framed bar under a raised pill', (tester) async {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        final spec = await _bar(tester, mode: mode);
        final gray2 = await _token(tester, FortalTokens.gray2, mode: mode);
        final gray3 = await _token(tester, FortalTokens.gray3, mode: mode);
        final gray7 = await _token(tester, FortalTokens.gray7, mode: mode);
        final frame =
            spec.container.spec.box!.spec.decoration! as BoxDecoration;
        final pill = _decoration(spec.indicator!);

        expect(frame.color, gray3, reason: mode.name);
        expect(_edge(frame), gray7, reason: mode.name);
        expect(frame.borderRadius, BorderRadius.circular(14));
        expect(pill.color, gray2, reason: mode.name);
        expect(_edge(pill), gray7, reason: mode.name);
        expect(pill.borderRadius, BorderRadius.circular(11));
        expect(pill.boxShadow, isNotEmpty);
      }
    });

    testWidgets('the pill glides over 200ms on the standard ease', (
      tester,
    ) async {
      final spec = await _bar(tester);

      expect(
        spec.indicatorMotion,
        AnimationConfig.curve(
          duration: FortalMotion.standard,
          curve: FortalMotion.easeStandard,
        ),
      );
    });

    testWidgets('high contrast lifts both borders to 3:1', (tester) async {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        final spec = await _bar(tester, mode: mode, highContrast: true);
        final page = await _token(tester, FortalTokens.gray1, mode: mode);
        final frame =
            spec.container.spec.box!.spec.decoration! as BoxDecoration;
        final pill = _decoration(spec.indicator!);

        for (final (name, edge, ground) in [
          ('bar border on the page', _edge(frame), page),
          ('bar border on the bar', _edge(frame), frame.color!),
          ('pill border on the bar', _edge(pill), frame.color!),
          ('pill border on the pill', _edge(pill), pill.color!),
        ]) {
          expect(
            contrastRatio(edge, ground),
            greaterThanOrEqualTo(3),
            reason: '${mode.name} $name',
          );
        }
      }
    });
  });

  group('FortalTab', () {
    testWidgets('labels are muted, then foreground, then the accent text', (
      tester,
    ) async {
      final rest = await _tab(tester);
      final hovered = await _tab(tester, states: {WidgetState.hovered});
      final selected = await _tab(
        tester,
        accent: .serra,
        states: {WidgetState.selected, WidgetState.hovered},
      );

      expect(rest.label.spec.style!.fontSize, 13);
      expect(rest.label.spec.style!.fontWeight, FontWeight.w500);
      expect(
        rest.label.spec.style!.color,
        await _token(tester, FortalTokens.gray10),
      );
      expect(
        hovered.label.spec.style!.color,
        await _token(tester, FortalTokens.gray12),
      );
      expect(
        selected.label.spec.style!.color,
        await _token(tester, FortalTokens.accent11, accent: .serra),
      );
      expect(selected.label.spec.style!.fontWeight, FontWeight.w500);
    });

    testWidgets('high contrast lifts labels to 4.5:1 on the bar and pill', (
      tester,
    ) async {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        for (final accent in FortalAccentColor.values) {
          final bar = await _token(tester, FortalTokens.gray3, mode: mode);
          final pill = await _token(tester, FortalTokens.gray2, mode: mode);
          for (final (name, theme, family) in [
            ('theme', true, false),
            ('family flag', false, true),
          ]) {
            final rest = await _tab(
              tester,
              mode: mode,
              accent: accent,
              themeHighContrast: theme,
              highContrast: family,
            );
            final selected = await _tab(
              tester,
              mode: mode,
              accent: accent,
              themeHighContrast: theme,
              highContrast: family,
              states: {WidgetState.selected},
            );
            final why = '${mode.name} ${accent.name} $name';

            expect(
              contrastRatio(rest.label.spec.style!.color!, bar),
              greaterThanOrEqualTo(4.5),
              reason: '$why resting label',
            );
            expect(
              contrastRatio(rest.icon.spec.color!, bar),
              greaterThanOrEqualTo(4.5),
              reason: '$why resting icon',
            );
            expect(
              contrastRatio(selected.label.spec.style!.color!, pill),
              greaterThanOrEqualTo(4.5),
              reason: '$why selected label',
            );
          }
        }
      }
    });

    testWidgets('a disabled tab shows at 50%', (tester) async {
      await tester.pumpRemixApp(
        const _Tabs(disabled: {'Billing'}),
        accent: .orla,
      );
      await tester.pumpAndSettle();

      expect(_shownOpacity(tester, find.text('Billing')), closeTo(0.5, 1e-9));
      expect(_shownOpacity(tester, find.text('Password')), 1);
    });
  });

  group('FortalTabView', () {
    test('defaults to the exported panel animation style', () {
      const view = FortalTabView(tabId: 'a', child: SizedBox());

      expect(view.animationStyle, same(fortalTabViewAnimationStyle));
      expect(
        fortalTabViewAnimationStyle.duration,
        const Duration(milliseconds: 460),
      );
      expect(fortalTabViewAnimationStyle.reverseDuration, FortalMotion.instant);
    });

    testWidgets('the panel sits 16px under the bar in 13px secondary text', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Tabs(), accent: .orla);
      await tester.pumpAndSettle();

      final bar = tester.getRect(find.byType(RemixTabBar));
      final panel = tester.getRect(find.byType(FortalTabView).first);
      final style = DefaultTextStyle.of(
        tester.element(find.text('Account panel')),
      ).style;

      expect(tester.getTopLeft(find.text('Account panel')).dy - bar.bottom, 16);
      expect(panel.top, bar.bottom);
      expect(style.fontSize, 13);
      expect(style.color, await _token(tester, FortalTokens.gray11));
    });

    testWidgets('panels fade and slide in the direction the selection moved', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Tabs(), accent: .orla);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Password'));
      await tester.pump();
      final incoming = find.text('Password panel');
      final outgoing = find.text('Account panel');

      expect(_shownOpacity(tester, incoming), 0);
      expect(_shiftOf(tester, incoming), 8);
      expect(
        tester.getSemantics(incoming),
        matchesSemantics(label: 'Password panel'),
        reason: 'the panel fading in is already announced',
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(
        _shownOpacity(tester, outgoing),
        closeTo(1 - FortalMotion.easeStandard.transform(0.5), 1e-6),
      );
      expect(
        _shiftOf(tester, outgoing),
        closeTo(-6 * FortalMotion.easeStandard.transform(0.5), 1e-6),
      );
      expect(
        _shownOpacity(tester, incoming),
        closeTo(FortalMotion.easeEnter.transform(0.25), 1e-6),
      );

      await tester.pump(const Duration(milliseconds: 150));
      final spring = FortalSpringCurve.smooth;
      expect(_shownOpacity(tester, incoming), 1);
      expect(
        _shiftOf(tester, incoming),
        closeTo(
          8 * (1 - spring.transform(200 / spring.duration.inMilliseconds)),
          1e-6,
        ),
      );

      await tester.pumpAndSettle();
      expect(_shiftOf(tester, incoming), 0);
      expect(outgoing, findsNothing);

      await tester.tap(find.text('Account'));
      await tester.pump();
      expect(_shiftOf(tester, find.text('Account panel')), -8);
    });

    testWidgets('a null transition swaps panels at once', (tester) async {
      await tester.pumpRemixApp(
        const _Tabs(transitionBuilder: null),
        accent: .orla,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Password'));
      await tester.pump();

      expect(_shownOpacity(tester, find.text('Password panel')), 1);
      expect(find.text('Account panel'), findsNothing);
    });
  });
}

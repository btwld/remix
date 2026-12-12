import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

Finder get _button => find.byType(RemixButton);

/// The painted box, inside the 40px touch target.
Rect _box(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: _button,
        matching: find.byWidgetPredicate(
          // The box adapter is the painted button, which Remix does not export.
          (widget) => widget.runtimeType.toString() == 'RemixBoxAdapter',
        ),
      )
      .first,
);

/// Records clipboard writes. Pass [pending] to choose when each completes.
List<String> _mockClipboard(
  WidgetTester tester, {
  bool refuse = false,
  List<Completer<void>>? pending,
}) {
  final written = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method != 'Clipboard.setData') return null;
      if (refuse) throw PlatformException(code: 'denied');
      written.add((call.arguments as Map)['text'] as String);
      if (pending != null) {
        final write = Completer<void>();
        pending.add(write);
        await write.future;
      }

      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );

  return written;
}

Future<StyleSpec<ButtonSpec>> _resolve(
  WidgetTester tester, {
  FortalCopyButtonVariant variant = .outline,
  FortalThemeMode mode = .light,
  bool highContrast = false,
  Set<WidgetState> states = const {},
}) => resolveInFortalTheme(
  tester,
  (context) => fortalButtonStyle(
    variant: variant == .outline ? .surface : .ghost,
    size: .size1,
  ).merge(fortalCopyButtonStyle(variant: variant)).build(context),
  accent: .orla,
  mode: mode,
  highContrast: highContrast,
  states: states,
);

Color? _fill(StyleSpec<ButtonSpec> style) =>
    (style.spec.container.spec.box?.spec.decoration as BoxDecoration?)?.color;

List<BoxShadow>? _shadows(StyleSpec<ButtonSpec> style) =>
    (style.spec.container.spec.box?.spec.decoration as BoxDecoration?)
        ?.boxShadow;

Color? _frame(StyleSpec<ButtonSpec> style) =>
    style.spec.containerEffects?.behindContent?.shadows.single.color;

Color _glyphColor(WidgetTester tester) {
  final icon = find.descendant(of: _button, matching: find.byType(Icon));
  if (icon.evaluate().isNotEmpty) return tester.widget<Icon>(icon).color!;

  return tester.widget<FortalDrawnStroke>(find.byType(FortalDrawnStroke)).color;
}

void main() {
  group('FortalCopyButton phases', () {
    testWidgets('copies, confirms in the success tone, and resets', (
      tester,
    ) async {
      final written = _mockClipboard(tester);
      var copied = 0;
      final success = await resolveInFortalTheme(
        tester,
        FortalTokens.success.resolve,
      );
      await tester.pumpRemixApp(
        FortalCopyButton(value: 'npm i remix', onCopied: () => copied++),
      );
      final idleWidth = tester.getSize(_button).width;

      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(written, ['npm i remix']);
      expect(copied, 1);
      expect(find.text('Copied'), findsWidgets);
      expect(find.byType(FortalDrawnStroke), findsOneWidget);
      expect(_glyphColor(tester), success);
      expect(tester.getSize(_button).width, idleWidth);

      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FortalDrawnStroke), findsNothing);
      expect(find.byType(Icon), findsOneWidget);
    });

    testWidgets('a refused write shows the failure in the danger tone', (
      tester,
    ) async {
      _mockClipboard(tester, refuse: true);
      final danger = await resolveInFortalTheme(
        tester,
        FortalTokens.error9.resolve,
      );
      await tester.pumpRemixApp(const FortalCopyButton(value: 'secret'));
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Failed'), findsWidgets);
      expect(find.byType(FortalDrawnStroke), findsNothing);
      final mark = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(FortalSwap),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(mark.painter, isNotNull);
      expect(
        tester
            .widget<TweenAnimationBuilder<Color?>>(
              find.byType(TweenAnimationBuilder<Color?>),
            )
            .tween
            .end,
        danger,
      );
    });

    testWidgets('announces each outcome politely', (tester) async {
      _mockClipboard(tester);
      await tester.pumpRemixApp(
        const FortalCopyButton(value: 'a', iconOnly: true),
      );
      tester.takeAnnouncements();
      await tester.tap(_button);
      await tester.pump();
      final copied = tester.takeAnnouncements().single;
      expect(copied.message, 'Copied');
      expect(copied.assertiveness, Assertiveness.polite);

      _mockClipboard(tester, refuse: true);
      await tester.tap(_button);
      await tester.pump();
      expect(tester.takeAnnouncements().map((a) => a.message), ['Failed']);
      await tester.pump(const Duration(milliseconds: 1800));
      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('changing the value keeps the original callback but clears '
        'feedback and pending announcements', (tester) async {
      final writes = <Completer<void>>[];
      final written = _mockClipboard(tester, pending: writes);
      final copied = <String>[];
      Future<void> pump(String value) => tester.pumpRemixApp(
        FortalCopyButton(value: value, onCopied: () => copied.add(value)),
      );
      await pump('A');
      await tester.tap(_button);
      await pump('B');
      writes.first.complete();
      await tester.pump();
      expect(written, ['A']);
      expect(copied, ['A']);
      expect(tester.widget<RemixButton>(_button).label, 'Copy');
      expect(tester.takeAnnouncements(), isEmpty);

      await tester.tap(_button);
      writes.last.complete();
      await tester.pump();
      expect(written, ['A', 'B']);
      expect(copied, ['A', 'B']);
      expect(tester.widget<RemixButton>(_button).label, 'Copied');
      expect(tester.takeAnnouncements().single.message, 'Copied');
      await pump('C');
      expect(tester.widget<RemixButton>(_button).label, 'Copy');
    });

    for (final firstSucceeds in [true, false]) {
      testWidgets('an older ${firstSucceeds ? 'success' : 'refusal'} cannot '
          'replace or reannounce the newer result', (tester) async {
        final writes = <Completer<void>>[];
        _mockClipboard(tester, pending: writes);
        final copied = <int>[];
        for (final press in [1, 2]) {
          await tester.pumpRemixApp(
            FortalCopyButton(value: 'a', onCopied: () => copied.add(press)),
          );
          await tester.tap(_button);
        }
        final refusal = PlatformException(code: 'denied');
        if (firstSucceeds) {
          writes.last.completeError(refusal);
        } else {
          writes.last.complete();
        }
        await tester.pump();
        final latest = firstSucceeds ? 'Failed' : 'Copied';
        expect(tester.takeAnnouncements().single.message, latest);
        await tester.pump(const Duration(milliseconds: 1000));
        if (firstSucceeds) {
          writes.first.complete();
        } else {
          writes.first.completeError(refusal);
        }
        await tester.pump();
        expect(copied, [firstSucceeds ? 1 : 2]);
        expect(tester.widget<RemixButton>(_button).label, latest);
        expect(tester.takeAnnouncements(), isEmpty);
        await tester.pump(const Duration(milliseconds: 800));
        expect(tester.widget<RemixButton>(_button).label, 'Copy');
      });
    }

    testWidgets('disposal cancels pending notifications', (tester) async {
      final writes = <Completer<void>>[];
      _mockClipboard(tester, pending: writes);
      var copies = 0;
      await tester.pumpRemixApp(
        FortalCopyButton(value: 'a', onCopied: () => copies++),
      );
      await tester.tap(_button);
      await tester.pumpRemixApp(const SizedBox());
      writes.single.complete();
      await tester.pump();
      expect(copies, 0);
      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('an earlier copy finishing first does not cut the later '
        'one short', (tester) async {
      final writes = <Completer<void>>[];
      _mockClipboard(tester, pending: writes);
      await tester.pumpRemixApp(const FortalCopyButton(value: 'a'));
      await tester.tap(_button);
      await tester.pump();
      await tester.tap(_button);
      await tester.pump();
      expect(writes, hasLength(2));

      writes[0].complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      writes[1].complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byType(FortalDrawnStroke),
        findsOneWidget,
        reason: 'The second copy holds the check for its own 1800ms.',
      );

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FortalDrawnStroke), findsNothing);
    });

    testWidgets('each copy redraws the check', (tester) async {
      _mockClipboard(tester);
      await tester.pumpRemixApp(const FortalCopyButton(value: 'a'));
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final first = tester.element(find.byType(FortalDrawnStroke));

      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        tester.element(find.byType(FortalDrawnStroke)),
        isNot(same(first)),
      );
    });
  });

  group('FortalCopyButton look', () {
    testWidgets('is 32px tall with 12px sides around a 16px glyph and the '
        'widest word', (tester) async {
      await tester.pumpRemixApp(const FortalCopyButton(value: 'a'));
      final box = _box(tester);
      final glyph = tester.getRect(find.byType(Icon));
      final widest = tester.getSize(find.text('Copied')).width;

      expect(box.height, 32);
      expect(glyph.size, const Size.square(16));
      // 12px of padding inside the 1px border.
      expect(glyph.left - box.left, 13);
      expect(box.width, 13 + 16 + 8 + widest + 13);
    });

    testWidgets('icon only is a 32px square named by its label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(
        const FortalCopyButton(value: 'a', iconOnly: true),
      );

      expect(_box(tester).size, const Size.square(32));
      expect(
        tester.getCenter(find.byType(Icon)),
        _box(tester).center,
        reason: 'The glyph sits in the middle of the square.',
      );
      expect(find.bySemanticsLabel('Copy'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('outline: surface in the border, muted under the pointer '
        'with no shadow', (tester) async {
      final rest = await _resolve(tester);
      final hovered = await _resolve(tester, states: {WidgetState.hovered});
      final pressed = await _resolve(
        tester,
        states: {WidgetState.hovered, WidgetState.pressed},
      );
      final gray = await resolveInFortalTheme(
        tester,
        (context) => [
          FortalTokens.gray2.resolve(context),
          FortalTokens.gray3.resolve(context),
          FortalTokens.gray7.resolve(context),
        ],
        accent: .orla,
      );

      expect(_fill(rest), gray[0]);
      expect(_frame(rest), gray[2]);
      expect(_fill(hovered), gray[1]);
      expect(_shadows(hovered) ?? const [], isEmpty);
      expect(_fill(pressed), gray[1]);
      expect(
        rest.spec.container.spec.box?.spec.decoration,
        isA<BoxDecoration>().having(
          (d) => d.borderRadius,
          'radius',
          BorderRadius.circular(14),
        ),
      );
    });

    testWidgets('plain inks its secondary text under the pointer', (
      tester,
    ) async {
      final rest = await _resolve(tester, variant: .plain);
      final hovered = await _resolve(
        tester,
        variant: .plain,
        states: {WidgetState.hovered},
      );
      final ink = await resolveInFortalTheme(
        tester,
        (context) => [
          FortalTokens.gray11.resolve(context),
          FortalTokens.gray12.resolve(context),
        ],
        accent: .orla,
      );

      expect(rest.spec.label.spec.style?.color, ink[0]);
      expect(hovered.spec.label.spec.style?.color, ink[1]);
      expect(_frame(rest), isNull);
    });

    testWidgets('disabled shows at 50% and keeps its colors', (tester) async {
      final disabled = await _resolve(tester, states: {WidgetState.disabled});
      final rest = await _resolve(tester);

      expect(
        disabled.widgetModifiers
            ?.whereType<OpacityModifier>()
            .lastOrNull
            ?.opacity,
        0.5,
      );
      expect(
        disabled.spec.label.spec.style?.color,
        rest.spec.label.spec.style?.color,
      );
    });

    testWidgets('keyboard focus draws the 2px ring 2px out', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focused = await _resolve(tester, states: {WidgetState.focused});
      final ring = focused.spec.containerEffects!;
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );

      expect(ring.outline.color, focus8);
      expect(ring.outline.width, 2);
      expect(ring.outlineOffset, 2);
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the border to 3:1 and keeps the '
          'plain text at 4.5:1 in ${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final outline = await _resolve(tester, mode: mode, highContrast: true);
        final plain = await _resolve(
          tester,
          variant: .plain,
          mode: mode,
          highContrast: true,
        );
        final normal = await _resolve(tester, mode: mode);

        expect(
          contrastRatio(_frame(normal)!, colors.colorBackground),
          lessThan(3),
          reason: 'The default look keeps the quiet border.',
        );
        expect(
          contrastRatio(_frame(outline)!, colors.colorBackground),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(
            plain.spec.label.spec.style!.color!,
            colors.colorBackground,
          ),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });
}

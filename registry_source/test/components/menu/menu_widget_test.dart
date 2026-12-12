import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// `RemixFlexBoxAdapter` is `@internal` to `remix`, but this sibling package's
// tests need it to read the container spec Remix resolved for a Fortal recipe.
// Suppressed per-use below, so a future accidental internal-member use still
// gets flagged.
import 'package:remix/src/rendering/remix_box_effects.dart';
import 'package:remix/src/utilities/remix_path_icon.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/test_helpers.dart';

void main() {
  for (final variant in FortalMenuVariant.values) {
    testWidgets(
      '${variant.name} distinguishes checked, highlighted, and submenu-open surfaces',
      (tester) async {
        final menuController = MenuController();
        final submenuController = MenuController();
        await tester.pumpRemixApp(
          FortalMenu<String>(
            variant: variant,
            controller: menuController,
            trigger: const RemixMenuTrigger(label: 'Options'),
            onSelected: (_) {},
            items: [
              const RemixMenuCheckboxItem(
                value: 'checked',
                label: 'Checked',
                checked: true,
                closeOnActivate: false,
              ),
              const RemixMenuRadioGroup(
                value: 'compact',
                items: [
                  RemixMenuRadioItem(
                    value: 'compact',
                    label: 'Compact',
                    closeOnActivate: false,
                  ),
                  RemixMenuRadioItem(
                    value: 'comfortable',
                    label: 'Comfortable',
                    closeOnActivate: false,
                  ),
                ],
              ),
              RemixMenuSubmenu(
                controller: submenuController,
                label: 'More',
                items: const [
                  RemixMenuItem(value: 'archive', label: 'Archive'),
                ],
              ),
              const RemixMenuItem(
                value: 'locked',
                label: 'Locked',
                enabled: false,
              ),
            ],
          ),
        );

        menuController.open();
        await tester.pump();

        final context = tester.element(find.text('Checked'));
        // Solid marks the row with the muted neutral fill, soft with a faint
        // accent tint; an open submenu keeps its row marked.
        final highlighted = switch (variant) {
          .solid => FortalTokens.gray3.resolve(context),
          .soft => FortalTokens.accentA3.resolve(context),
        };
        // One frame lands the hover, then the 150ms fill runs.
        // One frame lands the hover, then the 150ms fill runs.
        Future<void> settle() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
        }

        expect(_menuRowColor(tester, 'Checked'), isClearColour);
        expect(_menuRowColor(tester, 'Compact'), isClearColour);
        expect(_menuRowColor(tester, 'Comfortable'), isClearColour);
        expect(_menuRowColor(tester, 'More'), isClearColour);

        submenuController.open();
        await tester.pump();
        await settle();
        expect(_menuRowColor(tester, 'More'), highlighted);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        await mouse.moveTo(tester.getCenter(find.text('Checked')));
        await settle();
        expect(_menuRowColor(tester, 'Checked'), highlighted);

        await mouse.moveTo(Offset.zero);
        await settle();
        await mouse.moveTo(tester.getCenter(find.text('Compact')));
        await settle();
        expect(_menuRowColor(tester, 'Compact'), highlighted);

        await mouse.moveTo(Offset.zero);
        await settle();
        await mouse.moveTo(tester.getCenter(find.text('Comfortable')));
        await settle();
        expect(_menuRowColor(tester, 'Comfortable'), highlighted);

        await mouse.moveTo(Offset.zero);
        await settle();
        await mouse.moveTo(tester.getCenter(find.text('More')));
        await settle();
        expect(_menuRowColor(tester, 'More'), highlighted);

        await mouse.moveTo(Offset.zero);
        await settle();
        await mouse.moveTo(tester.getCenter(find.text('Locked')));
        await settle();
        expect(_menuRowColor(tester, 'Locked'), isClearColour);
      },
    );
  }

  for (final variant in FortalMenuVariant.values) {
    for (final size in FortalMenuSize.values) {
      for (final highContrast in [false, true]) {
        testWidgets(
          '${variant.name} ${size.name} indicators follow Fortal foreground states'
          '${highContrast ? ' at high contrast' : ''}',
          (tester) async {
            final controller = MenuController();
            await tester.pumpRemixApp(
              FortalMenu<String>(
                controller: controller,
                variant: variant,
                size: size,
                highContrast: highContrast,
                trigger: const RemixMenuTrigger(label: 'Options'),
                onSelected: (_) {},
                items: const [
                  RemixMenuCheckboxItem(
                    value: 'checked',
                    label: 'Checked',
                    checked: true,
                    closeOnActivate: false,
                  ),
                  RemixMenuRadioGroup(
                    value: 'compact',
                    items: [
                      RemixMenuRadioItem(
                        value: 'compact',
                        label: 'Compact',
                        closeOnActivate: false,
                      ),
                    ],
                  ),
                  RemixMenuCheckboxItem(
                    value: 'disabled',
                    label: 'Disabled',
                    checked: true,
                    enabled: false,
                  ),
                ],
              ),
            );

            controller.open();
            await tester.pump();

            IconSpec indicatorSpec(String label) => tester
                .widget<RemixPathIcon>(
                  find.byKey(ValueKey('remix-menu-indicator-$label')),
                )
                .styleSpec
                .spec;

            final context = tester.element(find.text('Checked'));
            // Indicators stay ink on the neutral highlight; a disabled row
            // fades as a whole instead of recoloring.
            final idleColor = FortalTokens.gray12.resolve(context);
            final disabledColor = idleColor;
            final highlightedColor = idleColor;
            const expectedSize = 16.0;

            expect(indicatorSpec('Checked').color, idleColor);
            expect(indicatorSpec('Checked').size, expectedSize);
            expect(indicatorSpec('Compact').color, idleColor);
            expect(indicatorSpec('Compact').size, expectedSize);
            expect(indicatorSpec('Disabled').color, disabledColor);
            expect(indicatorSpec('Disabled').size, expectedSize);

            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: Offset.zero);
            addTearDown(mouse.removePointer);
            await mouse.moveTo(tester.getCenter(find.text('Checked')));
            await tester.pump();

            expect(indicatorSpec('Checked').color, highlightedColor);
            expect(indicatorSpec('Checked').size, expectedSize);
          },
        );
      }
    }
  }

  for (final size in FortalMenuSize.values) {
    testWidgets('${size.name} pins the solid panel and icon metrics', (
      tester,
    ) async {
      final controller = MenuController();
      await tester.pumpRemixApp(
        FortalMenu<String>(
          controller: controller,
          size: size,
          trigger: const RemixMenuTrigger(label: 'Options', icon: Icons.tune),
          onSelected: (_) {},
          items: const [
            RemixMenuItem(
              value: 'rename',
              label: 'Rename',
              leadingIcon: Icons.edit_outlined,
            ),
            RemixMenuSubmenu(
              label: 'More',
              items: [RemixMenuItem(value: 'nested', label: 'Nested')],
            ),
          ],
        ),
      );

      controller.open();
      await tester.pump();

      final context = tester.element(find.text('Rename'));
      // Icons are 16px and the trigger gap 8px at both sizes; only the row
      // height steps.
      const contentIconSize = 16.0;
      const subtriggerIconSize = 16.0;
      final triggerGap = FortalTokens.space2.resolve(context);

      final resolved = fortalMenuStyle(size: size).resolve(context).spec;
      expect(
        (resolved.overlay.spec.box?.spec.decoration as BoxDecoration?)?.color,
        FortalTokens.colorPanelSolid.resolve(context),
      );
      expect(resolved.containerEffects?.backdropBlur, 0);

      expect(
        tester.getSize(find.byIcon(Icons.edit_outlined)),
        const Size.square(contentIconSize),
      );
      expect(
        tester
            .widget<RemixPathIcon>(
              find.byKey(const ValueKey('remix-menu-submenu-chevron-More')),
            )
            .styleSpec
            .spec
            .size,
        subtriggerIconSize,
      );

      expect(
        tester.getSize(find.byIcon(Icons.tune)),
        const Size.square(contentIconSize),
      );
      expect(
        _rowAround(tester, 'Options').styleSpec.spec.flex?.spec.spacing,
        triggerGap,
      );
    });
  }

  testWidgets(
    'unnamed FortalMenu accepts RemixMenuTrigger.builder and keeps recipes',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = MenuController();
      await tester.pumpRemixApp(
        FortalMenu<String>(
          controller: controller,
          size: .size1,
          trigger: RemixMenuTrigger.builder(
            label: 'Account menu',
            builder: (context, state, child) =>
                const FortalAvatar(label: 'LF', size: .size2),
          ),
          onSelected: (_) {},
          items: const [RemixMenuItem(value: 'profile', label: 'View profile')],
        ),
      );

      expect(find.text('LF'), findsOneWidget);
      expect(find.text('Account menu'), findsNothing);
      expect(find.bySemanticsLabel('Account menu').evaluate().length, 1);
      expect(find.bySemanticsLabel('LF').evaluate().length, 0);
      semantics.dispose();

      await tester.tap(find.text('LF'));
      await tester.pump();

      expect(find.text('View profile'), findsOneWidget);

      final context = tester.element(find.text('View profile'));
      final overlay = tester.widget<Box>(
        find
            .ancestor(
              of: find
                  .ancestor(
                    of: find.text('View profile'),
                    matching: find.byType(ColumnBox),
                  )
                  .first,
              matching: find.byType(Box),
            )
            .first,
      );
      expect(
        (overlay.styleSpec?.spec.decoration as BoxDecoration?)?.color,
        FortalTokens.colorPanelSolid.resolve(context),
      );
      expect(_menuRowColor(tester, 'View profile'), isClearColour);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('View profile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        _menuRowColor(tester, 'View profile'),
        FortalTokens.gray3.resolve(context),
      );
    },
  );

  for (final early in [true, false]) {
    testWidgets(
      'arrow entry ${early ? 'during' : 'after'} opening keeps focus and selects once',
      (tester) async {
        final trigger = FocusNode();
        addTearDown(trigger.dispose);
        final selected = <String>[];
        await tester.pumpRemixApp(
          FortalMenu<String>(
            triggerFocusNode: trigger,
            trigger: const RemixMenuTrigger(label: 'File'),
            onSelected: selected.add,
            items: const [
              RemixMenuItem(value: 'copy', label: 'Copy'),
              RemixMenuItem(value: 'paste', label: 'Paste'),
            ],
          ),
        );

        trigger.requestFocus();
        await tester.pumpAndSettle();
        expect(trigger.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 65));
        if (!early) await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        FocusNode copy() => Focus.of(tester.element(find.text('Copy')));
        final row = copy();
        expect(row.hasPrimaryFocus, isTrue);
        await tester.pumpAndSettle();
        expect(copy(), same(row));
        expect(row.hasPrimaryFocus, isTrue);
        expect(selected, isEmpty);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(selected, ['copy']);
        expect(find.text('Copy'), findsNothing);
        expect(trigger.hasPrimaryFocus, isTrue);
      },
    );
  }

  testWidgets('rows stay menu items while the panel fades in', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpRemixApp(
      FortalMenu<String>(
        trigger: const RemixMenuTrigger(label: 'Open'),
        onSelected: (_) {},
        items: const [
          RemixMenuItem(value: 'a', label: 'Alpha'),
          RemixMenuItem(value: 'b', label: 'Bravo'),
        ],
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();

    for (final label in ['Alpha', 'Bravo']) {
      final fades = tester.widgetList<Opacity>(
        find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
      );
      expect(fades.map((fade) => fade.opacity), contains(0), reason: label);
      expect(
        tester.getSemantics(find.text(label)).getSemanticsData().role,
        SemanticsRole.menuItem,
        reason: label,
      );
    }
    semantics.dispose();
  });

  testWidgets(
    'FortalMenu.soft accepts RemixMenuTrigger.builder and opens items',
    (tester) async {
      await tester.pumpRemixApp(
        FortalMenu<String>.soft(
          trigger: RemixMenuTrigger.builder(
            label: 'Account menu',
            builder: (context, state, child) => const Icon(Icons.person),
          ),
          items: const [RemixMenuItem(value: 'profile', label: 'View profile')],
        ),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();

      expect(find.text('View profile'), findsOneWidget);
    },
  );
}

Color? _menuRowColor(WidgetTester tester, String label) {
  final box = _rowAround(tester, label).styleSpec.spec.box;
  return (box?.spec.decoration as BoxDecoration?)?.color;
}

/// The Remix row that owns the container spec of the trigger or item labelled
/// [label].
// ignore: invalid_use_of_internal_member
RemixFlexBoxAdapter _rowAround(WidgetTester tester, String label) =>
    tester.widget(
      find
          .ancestor(
            of: find.text(label),
            // ignore: invalid_use_of_internal_member
            matching: find.byType(RemixFlexBoxAdapter),
          )
          .first,
    );

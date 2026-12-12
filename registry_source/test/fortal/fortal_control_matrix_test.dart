import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../helpers/test_helpers.dart';
import 'calendar_recipes_test.dart' as calendars;

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      '$dark calendar family builds across palettes in RTL at 200 percent',
      (tester) async {
        for (final accent in FortalAccentColor.values) {
          for (final range in [false, true]) {
            await tester.pumpRemixApp(
              MediaQuery(
                data: const MediaQueryData(
                  size: Size(1000, 1000),
                  textScaler: TextScaler.linear(2),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: calendars.calendar(range: range),
                ),
              ),
              accent: accent,
              mode: dark ? .dark : .light,
              textDirection: TextDirection.rtl,
            );
            expect(
              tester
                  .getSize(
                    find.byType(range ? RemixRangeCalendar : RemixCalendar),
                  )
                  .width,
              greaterThanOrEqualTo(640),
            );
            expect(tester.takeException(), isNull);
          }
        }
      },
    );
  }

  group('Fortal control matrices', () {
    test('enum domains and defaults match Fortal specification', () {
      expect(FortalIconButtonSize.values, [
        FortalIconButtonSize.size1,
        FortalIconButtonSize.size2,
        FortalIconButtonSize.size3,
        FortalIconButtonSize.size4,
      ]);
      expect(FortalIconButtonVariant.values, [
        FortalIconButtonVariant.solid,
        FortalIconButtonVariant.soft,
        FortalIconButtonVariant.surface,
        FortalIconButtonVariant.outline,
        FortalIconButtonVariant.ghost,
      ]);
      expect(FortalCheckboxSize.values, [
        FortalCheckboxSize.size1,
        FortalCheckboxSize.size2,
        FortalCheckboxSize.size3,
      ]);
      expect(FortalCheckboxVariant.values, [
        FortalCheckboxVariant.surface,
        FortalCheckboxVariant.soft,
      ]);
      expect(FortalRadioSize.values, [
        FortalRadioSize.size1,
        FortalRadioSize.size2,
        FortalRadioSize.size3,
      ]);
      expect(FortalRadioVariant.values, [
        FortalRadioVariant.surface,
        FortalRadioVariant.soft,
        FortalRadioVariant.card,
      ]);
      expect(FortalSwitchSize.values, [
        FortalSwitchSize.size1,
        FortalSwitchSize.size2,
        FortalSwitchSize.size3,
      ]);
      expect(FortalSwitchVariant.values, [
        FortalSwitchVariant.surface,
        FortalSwitchVariant.soft,
      ]);
      expect(FortalProgressSize.values, [
        FortalProgressSize.size1,
        FortalProgressSize.size2,
        FortalProgressSize.size3,
      ]);
      expect(FortalProgressVariant.values, [
        FortalProgressVariant.surface,
        FortalProgressVariant.soft,
      ]);
      expect(FortalSpinnerSize.values, [
        FortalSpinnerSize.size1,
        FortalSpinnerSize.size2,
        FortalSpinnerSize.size3,
      ]);
      expect(FortalTextFieldSize.values, [
        FortalTextFieldSize.size1,
        FortalTextFieldSize.size2,
        FortalTextFieldSize.size3,
      ]);
      expect(FortalTextFieldVariant.values, [
        FortalTextFieldVariant.surface,
        FortalTextFieldVariant.soft,
      ]);
      expect(FortalSegmentedControlSize.values, [
        FortalSegmentedControlSize.size1,
        FortalSegmentedControlSize.size2,
        FortalSegmentedControlSize.size3,
      ]);
      expect(FortalTextAreaSize.values, [
        FortalTextAreaSize.size1,
        FortalTextAreaSize.size2,
        FortalTextAreaSize.size3,
      ]);
      expect(FortalDataListSize.values, [
        FortalDataListSize.size1,
        FortalDataListSize.size2,
        FortalDataListSize.size3,
      ]);
      // Text, Heading, Code, Kbd, and Link share one nine-step scale and one
      // weight enum instead of declaring five parallel copies.
      expect(FortalTextSize.values, [
        FortalTextSize.size1,
        FortalTextSize.size2,
        FortalTextSize.size3,
        FortalTextSize.size4,
        FortalTextSize.size5,
        FortalTextSize.size6,
        FortalTextSize.size7,
        FortalTextSize.size8,
        FortalTextSize.size9,
      ]);
      expect(FortalTextWeight.values, [
        FortalTextWeight.light,
        FortalTextWeight.regular,
        FortalTextWeight.medium,
        FortalTextWeight.bold,
      ]);
      expect(FortalCodeVariant.values, [
        FortalCodeVariant.solid,
        FortalCodeVariant.soft,
        FortalCodeVariant.outline,
        FortalCodeVariant.ghost,
      ]);
      expect(FortalLinkUnderline.values, [
        FortalLinkUnderline.auto,
        FortalLinkUnderline.always,
        FortalLinkUnderline.hover,
        FortalLinkUnderline.none,
      ]);

      const iconButton = FortalIconButton(
        semanticLabel: 'Add',
        icon: Icons.add,
      );
      const checkbox = FortalCheckbox(selected: false);
      const radio = FortalRadio<int>(value: 1, semanticLabel: 'Option');
      const switchControl = FortalSwitch(
        semanticLabel: 'Toggle',
        selected: false,
      );
      const progress = FortalProgress(value: 0.5);
      const spinner = FortalSpinner();
      const textField = FortalTextField();
      const skeleton = FortalSkeleton();
      const segmented = FortalSegmentedControl<int>(
        items: [RemixSegmentedControlItem(value: 1, label: 'One')],
        selectedValue: 1,
      );
      const textArea = FortalTextArea();
      const dataList = FortalDataList(items: []);

      expect(iconButton.size, FortalIconButtonSize.size2);
      expect(iconButton.variant, FortalIconButtonVariant.solid);
      expect(checkbox.size, FortalCheckboxSize.size2);
      expect(checkbox.variant, FortalCheckboxVariant.surface);
      expect(radio.size, FortalRadioSize.size2);
      expect(radio.variant, FortalRadioVariant.surface);
      expect(switchControl.size, FortalSwitchSize.size2);
      expect(switchControl.variant, FortalSwitchVariant.surface);
      expect(progress.size, FortalProgressSize.size2);
      expect(progress.variant, FortalProgressVariant.surface);
      expect(spinner.size, FortalSpinnerSize.size2);
      expect(spinner, isA<FortalSpinner>());
      expect(textField.size, FortalTextFieldSize.size2);
      expect(textField.variant, FortalTextFieldVariant.surface);
      expect(skeleton, isA<FortalSkeleton>());
      expect(segmented.size, FortalSegmentedControlSize.size2);
      expect(textArea.size, FortalTextAreaSize.size2);
      expect(textArea.variant, FortalTextFieldVariant.surface);
      expect(dataList.size, FortalDataListSize.size2);
      expect(dataList.highContrast, isFalse);

      // Typography sizes stay nullable so recipes can distinguish an omitted
      // size (the text3 token default) from an explicit token selection.
      const text = FortalText('Body');
      const heading = FortalHeading('Title');
      const code = FortalCode('code');
      const kbd = FortalKbd('Esc');
      const link = FortalLink('Docs');

      expect(text.size, isNull);
      expect(text.weight, isNull);
      expect(heading.size, FortalTextSize.size6);
      expect(heading.weight, FortalTextWeight.bold);
      expect(heading.headingLevel, 1);
      expect(code.size, isNull);
      expect(code.variant, FortalCodeVariant.soft);
      expect(kbd.size, isNull);
      expect(link.size, isNull);
      expect(link.underline, FortalLinkUnderline.auto);
    });

    for (final dark in [false, true]) {
      for (final accent in [FortalAccentColor.orla, FortalAccentColor.mar]) {
        testWidgets(
          '${accent.name}/${dark ? 'dark' : 'light'} accent recipes',
          (tester) async {
            final resolved = await resolveInFortalTheme(
              tester,
              (context) {
                expect(
                  FortalTheme.of(context).brightness,
                  dark ? Brightness.dark : Brightness.light,
                );
                return (
                  tokens: resolveFortalTokens(FortalTheme.of(context)),
                  button: fortalButtonStyle().build(context).spec,
                  iconButton: fortalIconButtonStyle().build(context).spec,
                  checkbox: fortalCheckboxStyle().build(context).spec,
                  radio: fortalRadioStyle().build(context).spec,
                  progress: fortalProgressStyle().build(context).spec,
                  badge: fortalBadgeStyle(tone: .accent).build(context).spec,
                  badgeInk: mixOklabPremultiplied(
                    FortalTokens.gray12.resolve(context),
                    FortalTokens.accent11.resolve(context),
                    dark ? .94 : .84,
                  ),
                );
              },
              accent: accent,
              mode: dark ? .dark : .light,
              states: {WidgetState.selected},
            );
            final color = resolved.tokens.accent;
            if (accent == .mar) {
              expect(
                color.scale.step(9),
                isNot(resolved.tokens.gray.scale.step(9)),
              );
            }
            // Every accent's labelled solid is the neutral ink.
            expect(color.solid, resolved.tokens.gray.scale.step(12));
            // Labelled fills read the solid role; marks read the indicator.
            expect(
              (resolved.button.container.spec.box!.spec.decoration
                      as BoxDecoration)
                  .color,
              color.solid,
            );
            expect(
              (resolved.iconButton.container.spec.decoration as BoxDecoration)
                  .color,
              color.solid,
            );
            expect(
              (resolved.checkbox.container.spec.decoration as BoxDecoration)
                  .color,
              color.indicator,
            );
            expect(
              (resolved.radio.container.spec.decoration as BoxDecoration).color,
              color.indicator,
            );
            expect(
              (resolved.progress.indicator.spec.decoration as BoxDecoration)
                  .color,
              // Mar's step 9 falls short on the light gray-3 track.
              color.scale.step(accent == .mar && !dark ? 10 : 9),
            );
            expect(resolved.badge.label.spec.style?.color, resolved.badgeInk);
          },
        );
      }
    }

    testWidgets('icon button sizes resolve exact square and icon metrics', (
      tester,
    ) async {
      const expected = <FortalIconButtonSize, (double, double)>{
        FortalIconButtonSize.size1: (32, 16),
        FortalIconButtonSize.size2: (40, 16),
        FortalIconButtonSize.size3: (44, 16),
        FortalIconButtonSize.size4: (48, 16),
      };

      for (final entry in expected.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalIconButtonStyle(size: entry.key).build(context),
        );
        final constraints = resolved.spec.container.spec.constraints!;
        expect(
          constraints,
          BoxConstraints.tightFor(
            width: entry.value.$1,
            height: entry.value.$1,
          ),
        );
        expect(resolved.spec.icon.spec.size, entry.value.$2);
      }
    });

    testWidgets('button recipes draw a three-quarter loading ring', (
      tester,
    ) async {
      final button = await resolveInFortalTheme(
        tester,
        (context) => fortalButtonStyle().build(context),
      );
      final iconButton = await resolveInFortalTheme(
        tester,
        (context) => fortalIconButtonStyle().build(context),
      );

      for (final spinner in [button.spec.spinner, iconButton.spec.spinner]) {
        // Any leaf field would switch the spinner to its leaf painter.
        expect(spinner.spec.leafRadius, isNull);
        expect(spinner.spec.opacity, isNull);
        expect(spinner.spec.size, 16);
        expect(spinner.spec.strokeWidth, 0.75);
        expect(spinner.spec.sweepAngle, closeTo(3 * math.pi / 2, 1e-9));
        expect(spinner.spec.duration, const Duration(milliseconds: 700));
      }
    });

    testWidgets('the spinner is a three-quarter ring, not leaves', (
      tester,
    ) async {
      final spec = await resolveInFortalTheme(
        tester,
        (context) => fortalSpinnerStyle().build(context).spec,
      );

      expect(spec.leafRadius, isNull);
      expect(spec.opacity, isNull);
      expect(spec.color, isNull);
      expect(spec.sweepAngle, closeTo(3 * math.pi / 2, 1e-9));
    });

    testWidgets('checkbox and radio sizes resolve exact control metrics', (
      tester,
    ) async {
      const expectedCheckbox = <FortalCheckboxSize, (double, double)>{
        FortalCheckboxSize.size1: (14, 14),
        FortalCheckboxSize.size2: (18, 18),
        FortalCheckboxSize.size3: (20, 20),
      };
      const expectedRadio = <FortalRadioSize, (double, double)>{
        FortalRadioSize.size1: (14, 6),
        FortalRadioSize.size2: (17, 7),
        FortalRadioSize.size3: (19, 7),
      };

      for (final entry in expectedCheckbox.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalCheckboxStyle(size: entry.key).build(context),
        );
        expect(
          resolved.spec.container.spec.constraints,
          BoxConstraints.tightFor(
            width: entry.value.$1,
            height: entry.value.$1,
          ),
        );
        expect(resolved.spec.indicator.spec.size, entry.value.$2);
      }

      for (final entry in expectedRadio.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalRadioStyle(size: entry.key).build(context),
        );
        expect(
          resolved.spec.container.spec.constraints,
          BoxConstraints.tightFor(
            width: entry.value.$1,
            height: entry.value.$1,
          ),
        );
        expect(
          resolved.spec.indicator.spec.constraints,
          BoxConstraints.tightFor(
            width: entry.value.$2,
            height: entry.value.$2,
          ),
        );
      }
    });

    testWidgets('switch sizes resolve exact track and thumb metrics', (
      tester,
    ) async {
      const expected = <FortalSwitchSize, (double, double, double)>{
        FortalSwitchSize.size1: (34, 20, 14),
        FortalSwitchSize.size2: (42, 24, 18),
        FortalSwitchSize.size3: (46, 26, 20),
      };

      for (final entry in expected.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalSwitchStyle(size: entry.key).build(context),
        );
        expect(
          resolved.spec.container.spec.constraints,
          BoxConstraints.tightFor(
            width: entry.value.$1,
            height: entry.value.$2,
          ),
        );
        expect(
          resolved.spec.thumb.spec.constraints,
          BoxConstraints.tightFor(
            width: entry.value.$3,
            height: entry.value.$3,
          ),
        );
      }
    });

    testWidgets('progress and spinner sizes resolve exact metrics', (
      tester,
    ) async {
      // Heights include the bar's 1px border; the track and fill sit inside.
      const progressHeights = <FortalProgressSize, double>{
        FortalProgressSize.size1: 5,
        FortalProgressSize.size2: 7,
        FortalProgressSize.size3: 9,
      };
      const spinnerSizes = <FortalSpinnerSize, double>{
        FortalSpinnerSize.size1: 12,
        FortalSpinnerSize.size2: 16,
        FortalSpinnerSize.size3: 20,
      };

      for (final entry in progressHeights.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalProgressStyle(size: entry.key).build(context),
        );
        expect(
          resolved.spec.container.spec.constraints?.maxHeight,
          entry.value,
        );
        expect(
          resolved.spec.track.spec.constraints?.maxHeight,
          entry.value - 2,
        );
        expect(
          resolved.spec.indicator.spec.constraints?.maxHeight,
          entry.value - 2,
        );
      }

      for (final entry in spinnerSizes.entries) {
        final resolved = await resolveInFortalTheme(
          tester,
          (context) => fortalSpinnerStyle(size: entry.key).build(context),
        );
        expect(resolved.spec.size, entry.value);
        expect(resolved.spec.strokeWidth, 0.75);
        expect(resolved.spec.duration, const Duration(milliseconds: 700));
      }
    });

    testWidgets('text field size and variant matrix resolves exact metrics', (
      tester,
    ) async {
      const expectedHeights = <FortalTextFieldSize, double>{
        FortalTextFieldSize.size1: 32,
        FortalTextFieldSize.size2: 40,
        FortalTextFieldSize.size3: 44,
      };
      final recipes =
          <({Color? color, RemixBoxEffectsSpec? containerEffects})>{};

      for (final variant in FortalTextFieldVariant.values) {
        for (final entry in expectedHeights.entries) {
          final resolved = await resolveInFortalTheme(
            tester,
            (context) => fortalTextFieldStyle(
              variant: variant,
              size: entry.key,
            ).build(context),
          );
          expect(
            resolved.spec.container.spec.constraints?.minHeight,
            entry.value,
            reason: '$variant ${entry.key}',
          );
          expect(
            resolved.spec.container.spec.constraints?.maxHeight,
            double.infinity,
          );
          expect(resolved.spec.containerEffects?.behindContent, isNotNull);
          if (entry.key == FortalTextFieldSize.size2) {
            final decoration =
                resolved.spec.container.spec.decoration as BoxDecoration;
            recipes.add((
              color: decoration.color,
              containerEffects: resolved.spec.containerEffects,
            ));
          }
        }
      }

      expect(recipes, hasLength(FortalTextFieldVariant.values.length));
    });
  });
}

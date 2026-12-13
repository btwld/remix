import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

Finder get _toggle => find.byType(RemixIconButton);

bool _obscured(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).obscureText;

Rect _shell(WidgetTester tester) => tester.getRect(
  find
      .ancestor(of: find.byType(EditableText), matching: find.byType(Row))
      .first,
);

RenderObject _eye(WidgetTester tester) => tester.renderObject(
  find.descendant(of: _toggle, matching: find.byType(CustomPaint)).last,
);

void main() {
  group('FortalPasswordField', () {
    testWidgets('hides the text until the toggle shows it, and names the '
        'toggle for what it will do', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(
        const SizedBox(width: 280, child: FortalPasswordField()),
      );

      expect(_obscured(tester), isTrue);
      expect(find.bySemanticsLabel('Show password'), findsOneWidget);

      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(_obscured(tester), isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);

      await tester.tap(_toggle);
      await tester.pumpAndSettle();
      expect(_obscured(tester), isTrue);
      semantics.dispose();
    });

    testWidgets('revealing and hiding keep the editor focused, preserve '
        'the selection and leave input assistance off', (tester) async {
      final focus = FocusNode();
      final controller = TextEditingController(text: 'a--b\'cd');
      addTearDown(focus.dispose);
      addTearDown(controller.dispose);
      await tester.pumpRemixApp(
        SizedBox(
          width: 280,
          child: FortalPasswordField(controller: controller, focusNode: focus),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      for (final selection in const [
        TextSelection(baseOffset: 5, extentOffset: 2),
        TextSelection.collapsed(offset: 3),
      ]) {
        controller.selection = selection;
        final before = controller.value;
        for (final obscured in [false, true]) {
          await mouse.down(tester.getCenter(_toggle));
          await mouse.up();
          await tester.pumpAndSettle();
          final editor = tester.widget<EditableText>(find.byType(EditableText));
          expect(editor.obscureText, obscured);
          expect(editor.autocorrect, isFalse);
          expect(editor.enableSuggestions, isFalse);
          expect(editor.enableIMEPersonalizedLearning, isFalse);
          expect(editor.smartDashesType, SmartDashesType.disabled);
          expect(editor.smartQuotesType, SmartQuotesType.disabled);
          expect(focus.hasPrimaryFocus, isTrue);
          expect(controller.value, before);
        }
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_obscured(tester), isFalse);
      expect(focus.hasFocus, isFalse);
    });

    testWidgets('a 30px toggle sits 5px inside the 40px field end', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const SizedBox(width: 280, child: FortalPasswordField()),
      );
      final field = tester.getRect(
        find.ancestor(of: _toggle, matching: find.byType(SizedBox)).first,
      );
      final toggle = tester.getRect(_toggle);
      final eye = tester.getRect(
        find.descendant(of: _toggle, matching: find.byType(CustomPaint)).last,
      );

      expect(field.height, 40);
      expect(toggle.size, const Size.square(30));
      // 4px inside the 1px border on the top, bottom and end.
      expect(toggle.top - field.top, 5);
      expect(field.right - toggle.right, 5);
      expect(eye.size, const Size.square(18));
      expect(_shell(tester).right, toggle.right);
    });

    testWidgets('the slash draws across the eye as the password shows', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const SizedBox(width: 280, child: FortalPasswordField()),
      );
      // Hidden: the eye's outline and pupil, no slash line.
      expect(_eye(tester), isNot(paints..line()));

      await tester.tap(_toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_eye(tester), paints..line());
      await tester.pumpAndSettle();
      expect(_eye(tester), paints..line());
    });

    testWidgets('the toggle inks while shown and presses to 0.96', (
      tester,
    ) async {
      final colors = await resolveInFortalTheme(
        tester,
        (context) => (
          FortalTokens.gray10.resolve(context),
          FortalTokens.gray12.resolve(context),
        ),
        accent: .orla,
      );
      final hidden = await resolveInFortalTheme(
        tester,
        (context) => fortalPasswordToggleStyle().build(context),
        accent: .orla,
      );
      final shown = await resolveInFortalTheme(
        tester,
        (context) => fortalPasswordToggleStyle(shown: true).build(context),
        accent: .orla,
      );
      final pressed = await resolveInFortalTheme(
        tester,
        (context) => fortalPasswordToggleStyle().build(context),
        accent: .orla,
        states: {WidgetState.pressed},
      );

      expect(hidden.spec.icon.spec.color, colors.$1);
      expect(shown.spec.icon.spec.color, colors.$2);
      expect(
        pressed.spec.container.spec.transform?.storage[0],
        closeTo(0.96, 1e-9),
      );
    });

    testWidgets('keyboard focus rings the toggle', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focused = await resolveInFortalTheme(
        tester,
        (context) => fortalPasswordToggleStyle().build(context),
        accent: .orla,
        states: {WidgetState.focused},
      );
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );

      expect(focused.spec.containerEffects!.outline.color, focus8);
      expect(focused.spec.containerEffects!.outline.width, 2);
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast keeps the resting eye at 3:1 in '
          '${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );

        expect(
          contrastRatio(colors.gray.scale.step(10), colors.colorSurface),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}

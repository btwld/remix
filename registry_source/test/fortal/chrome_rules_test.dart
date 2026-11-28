import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

typedef _Rules = ({
  Color sidebarEdge,
  Color sidebarFooter,
  Color appBarRule,
  Color panel,
  Color gray7,
  TextStyle title,
});

Future<_Rules> _rules(
  WidgetTester tester, {
  FortalThemeMode mode = .light,
  bool highContrast = false,
}) => resolveInFortalTheme(
  tester,
  (context) {
    final sidebar = fortalSidebarStyle().build(context).spec;
    final appBar = fortalAppBarStyle().build(context).spec;
    final edge =
        (sidebar.container.spec.box!.spec.decoration! as BoxDecoration).border!
            as BorderDirectional;
    final footer =
        (sidebar.footer.spec.decoration! as BoxDecoration).border! as Border;
    final rule =
        (appBar.toolbar.spec.decoration! as BoxDecoration).border! as Border;

    return (
      sidebarEdge: edge.end.color,
      sidebarFooter: footer.top.color,
      appBarRule: rule.bottom.color,
      panel: FortalTokens.colorPanelSolid.resolve(context),
      gray7: FortalTokens.gray7.resolve(context),
      title: appBar.title.spec.style!,
    );
  },
  mode: mode,
  highContrast: highContrast,
);

void main() {
  testWidgets('the sidebar and app bar draw the gray-7 rule', (tester) async {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      final rules = await _rules(tester, mode: mode);

      expect(rules.sidebarEdge, rules.gray7, reason: mode.name);
      expect(rules.sidebarFooter, rules.gray7, reason: mode.name);
      expect(rules.appBarRule, rules.gray7, reason: mode.name);
    }
  });

  testWidgets('the app bar title is 17px medium', (tester) async {
    final rules = await _rules(tester);

    expect(rules.title.fontSize, 17);
    expect(rules.title.fontWeight, FontWeight.w500);
  });

  testWidgets('high contrast lifts the rules to 3:1 on the panel', (
    tester,
  ) async {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      final rules = await _rules(tester, mode: mode, highContrast: true);

      for (final (name, rule) in [
        ('sidebar edge', rules.sidebarEdge),
        ('sidebar footer', rules.sidebarFooter),
        ('app bar', rules.appBarRule),
      ]) {
        expect(
          contrastRatio(rule, rules.panel),
          greaterThanOrEqualTo(3),
          reason: '${mode.name} $name',
        );
      }
    }
  });
}

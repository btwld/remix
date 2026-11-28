import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'text.dart';

part 'app_bar.g.dart';

/// Creates the default [AppBarStyler] for the Fortal app bar.
///
/// Configures a solid panel surface, a `space9` toolbar height over a 1px
/// gray-7 rule (gray 10 under the theme's high contrast), `space4`
/// horizontal padding, and a medium `size4` (17px) title, the weight of card
/// and dialog titles.
///
/// Merges [style] after the default styling to allow caller overrides.
@MixWidget(target: RemixAppBar.new)
AppBarStyler fortalAppBarStyle({
  AppBarStyler style = const AppBarStyler.create(),
}) => AppBarStyler(
  container: BoxStyler().color(FortalTokens.colorPanelSolid()),
  toolbar: BoxStyler()
      .padding(.horizontal(FortalTokens.space4()))
      .border(.bottom(.color(_ruleInk()).width(FortalTokens.borderWidth1()))),
  title: fortalTextStyle(size: .size4, weight: .medium),
  actions: FlexBoxStyler().spacing(FortalTokens.space3()),
  toolbarHeight: FortalTokens.space9(),
  spacing: FortalTokens.space3(),
).merge(style);

final _ruleInk = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

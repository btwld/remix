// The arithmetic behind FortalBreadcrumbs' one-line fit. The motion barrel
// leaves this file out, so an installed `ui.dart` does not export it; the
// component and its tests import it directly. It sits in this directory
// because a file under components/ installs as an item with its own export.

import 'dart:math' as math;

/// How a trail fits a width.
///
/// `widths` has one entry per slot of the trail: steps at even indices, and
/// at odd ones the separators between them, each a chevron with the space
/// on both its sides. `collapsed` counts the steps one mark stands for.
/// Their widths are 0, and so are the separators between them; the separator
/// after the last of them stays, and follows the mark. `lead` counts the
/// steps that stay ahead of the mark, and is 0 when nothing collapses.
typedef TrailFit = ({List<double> widths, int lead, int collapsed});

/// Fits the [natural] slot widths of a trail into [available].
///
/// A trail that fits keeps [natural]. Past that the separators keep their
/// widths and the steps take fair shares of the rest, shortest first. A step
/// cut narrower than [floor], the least that shows a glyph and an ellipsis,
/// would paint nothing, so where a share falls under it the steps collapse
/// one by one, from the start, into a mark [mark] wide, until every step
/// still showing reaches [floor] or none is left to collapse.
///
/// A leading step no wider than the mark stays ahead of it: the mark in its
/// place would take as much room. The last step, the current page, never
/// collapses: when nothing else can, it takes what is left, however little.
/// The widths and the mark stay within [available] unless what cannot shrink
/// is wider.
TrailFit fitTrail(
  List<double> natural,
  double available, {
  required double floor,
  required double mark,
}) {
  final total = natural.fold(0.0, (sum, width) => sum + width);
  if (total <= available) return (widths: natural, lead: 0, collapsed: 0);

  final last = natural.length ~/ 2;
  var lead = 0;
  while (lead < last && natural[2 * lead] <= mark) {
    lead++;
  }
  for (var collapsed = 0; ; collapsed++) {
    final widths = [
      for (final (index, width) in natural.indexed)
        trailShows(index, lead, collapsed) ? width : 0.0,
    ];
    var remaining = available - (collapsed > 0 ? mark : 0);
    for (var index = 1; index < widths.length; index += 2) {
      remaining -= widths[index];
    }
    final steps = [
      for (var index = 0; index < natural.length; index += 2)
        if (trailShows(index, lead, collapsed)) index,
    ]..sort((a, b) => natural[a].compareTo(natural[b]));
    for (final (order, index) in steps.indexed) {
      final share = math.max(0.0, remaining) / (steps.length - order);
      widths[index] = math.min(natural[index], share);
      remaining -= widths[index];
    }

    final legible = steps.every(
      (index) => widths[index] >= math.min(natural[index], floor),
    );
    if (legible || lead + collapsed == last) {
      return (
        widths: widths,
        lead: collapsed > 0 ? lead : 0,
        collapsed: collapsed,
      );
    }
  }
}

/// Whether the step or separator at [index] keeps its place in the line when
/// the mark follows [lead] steps and stands for the next [collapsed]: those
/// leading steps with their separators, and everything from the separator
/// after the last collapsed step on.
bool trailShows(int index, int lead, int collapsed) =>
    index < 2 * lead || index >= 2 * (lead + collapsed) - 1;

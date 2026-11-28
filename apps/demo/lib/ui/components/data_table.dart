import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/computed.dart' show mixOklabPremultiplied;
import '../theme/theme.dart';
import 'checkbox.dart';
import 'icon_button.dart';
import 'select.dart';

/// The sizes a data table comes in. Pixel values are at 100% theme scaling;
/// the header's 1px rule sits below its height.
enum FortalDataTableSize {
  /// 12px cell padding and 12px text, a 40px header and 44px rows.
  size1,

  /// 16px cell padding and 13px text, a 44px header and 52px rows. The
  /// default.
  size2,

  /// 20px cell padding and 15px text, a 48px header and 60px rows.
  size3,
}

/// The looks a data table comes in.
enum FortalDataTableVariant {
  /// A surface panel inside a 1px frame with a 14px corner. The default.
  surface,

  /// No panel or frame: rows on the page.
  ghost,
}

typedef _Scale = ({
  double padding,
  double headerHeight,
  double rowHeight,
  double sortIconSize,
  TextStyleToken text,
});

/// The Fortal DataTable recipe.
///
/// It reads top to bottom: the cells, rows, sort arrow and footer at the
/// size, then the variant's panel.
///
/// Header labels are muted and medium; a hovered or focused sortable header
/// darkens and shows a faint arrow. The sorted column is tinted from header to
/// last row, its header reads in ink and its arrow turns a half turn for a
/// descending sort. Rows fill faintly on hover and with the accent when
/// selected, easing over 200ms. The theme's high contrast lifts the muted
/// labels to gray 11 and the frame and rules to gray 10.
DataTableStyler fortalDataTableStyle({
  FortalDataTableSize size = .size2,
  FortalDataTableVariant variant = .surface,
  DataTableStyler style = const DataTableStyler.create(),
}) {
  final metrics = _scale(size);

  return _base(metrics)
      .merge(switch (variant) {
        .surface => _surface(),
        .ghost => DataTableStyler().color(const Color(0x00000000)),
      })
      .merge(style);
}

/// The cells, rows, sort arrow, footer and controls every data table shares.
DataTableStyler _base(_Scale metrics) => DataTableStyler()
    .cellText(
      TextStyler(style: metrics.text.mix()).color(FortalTokens.gray12()),
    )
    .headerLabel(
      TextStyler(style: metrics.text.mix())
          .fontWeight(FortalTokens.fontWeightMedium())
          .color(_mutedInk())
          // A sortable header under the pointer or keyboard focus darkens.
          .onHovered(TextStyler().color(FortalTokens.gray12()))
          .onFocused(TextStyler().color(FortalTokens.gray12()))
          .animate(_fast),
    )
    .footerLabel(
      TextStyler(
        style: FortalTokens.text2.mix(),
      ).fontWeight(FortalTokens.fontWeightRegular()).color(_mutedInk()),
    )
    .headerCell(
      _cell(metrics)
          // Keep the painter mounted so focusing a custom header preserves
          // its element and state.
          .wrap(
            fortalFocusRingModifier(
              visible: false,
              inset: FortalTokens.space2(),
            ),
          )
          .onFocusVisible(
            // Keep the common outline inside the padding of clipped tables.
            BoxStyler().fortalFocusRing(inset: FortalTokens.space2()),
          ),
    )
    .bodyCell(_cell(metrics))
    .selectionCell(BoxStyler().alignment(Alignment.center))
    .headerMinHeight(metrics.headerHeight)
    .rowMinHeight(metrics.rowHeight)
    .selectionColumnWidth(_selectionColumn())
    .sortIconSpacing(_pixels(6)())
    .sortIconPlacement(.inward)
    .sortIcon(
      IconStyler(color: const Color(0x00000000), size: metrics.sortIconSize)
          // ...and shows a faint arrow.
          .onHovered(IconStyler(color: _hintInk()))
          .onFocused(IconStyler(color: _hintInk()))
          .animate(_turn),
    )
    // The rule takes its own pixel below the label row instead of covering it.
    .headerRow(
      _rule(_headerRule()).padding(.bottom(FortalTokens.borderWidth1())),
    )
    .bodyRow(
      _rule(_bodyRule())
          .color(const Color(0x00000000))
          // Hover and selection are pure color layers, so a row never changes
          // geometry when either applies.
          .onHovered(.color(_hoverFill()))
          .onSelected(
            .color(_selectedFill()).onHovered(.color(_selectedHover())),
          )
          .animate(_standard),
    )
    .onSorted(
      DataTableStyler()
          .headerCell(BoxStyler().color(_columnTint()))
          .bodyCell(BoxStyler().color(_columnTint()))
          .headerLabel(TextStyler().color(FortalTokens.gray12()))
          .sortIcon(
            // The sorted arrow stays solid while its header is hovered.
            IconStyler(color: FortalTokens.gray12())
                .onHovered(IconStyler(color: FortalTokens.gray12()))
                .onFocused(IconStyler(color: FortalTokens.gray12())),
          ),
    )
    .onSortedDescending(
      DataTableStyler().sortIcon(IconStyler().wrap(.rotate(radians: math.pi))),
    )
    .footer(_footer())
    .selectionCheckbox(fortalCheckboxStyle(size: .size1))
    .pageButton(fortalIconButtonStyle(variant: .ghost, size: .size1))
    .pageSizeSelect(fortalSelectStyle(variant: .ghost, size: .size1));

_Scale _scale(FortalDataTableSize size) => switch (size) {
  .size1 => (
    padding: FortalTokens.space3(),
    // Sortable headers keep a full touch target.
    headerHeight: FortalTokens.touchTargetMin(),
    rowHeight: _pixels(44)(),
    sortIconSize: FortalTokens.dataTableSortIconSize1(),
    text: FortalTokens.text1,
  ),
  .size2 => (
    padding: FortalTokens.space4(),
    headerHeight: _pixels(44)(),
    rowHeight: _pixels(52)(),
    sortIconSize: FortalTokens.space4(),
    text: FortalTokens.text2,
  ),
  .size3 => (
    padding: FortalTokens.space20(),
    headerHeight: FortalTokens.space8(),
    rowHeight: _pixels(60)(),
    sortIconSize: FortalTokens.dataTableSortIconSize3(),
    text: FortalTokens.text3,
  ),
};

BoxStyler _cell(_Scale metrics) =>
    BoxStyler().padding(.horizontal(metrics.padding)).animate(_standard);

BoxStyler _rule(Color color) => BoxStyler().foregroundDecoration(
  BoxDecorationMix(
    border: BoxBorderMix.bottom(
      BorderSideMix(color: color, width: FortalTokens.borderWidth1()),
    ),
  ),
);

FlexBoxStyler _footer() => FlexBoxStyler()
    .direction(.horizontal)
    // The compact pager keeps full touch targets without crowding its labels.
    .spacing(FortalTokens.space1())
    .padding(.horizontal(FortalTokens.space4()))
    .padding(.vertical(FortalTokens.space2()))
    .foregroundDecoration(
      BoxDecorationMix(
        border: BoxBorderMix.top(
          BorderSideMix(
            color: _headerRule(),
            width: FortalTokens.borderWidth1(),
          ),
        ),
      ),
    );

DataTableStyler _surface() => DataTableStyler()
    .container(
      fortalSurfaceFrame(
        fillColor: FortalTokens.colorSurface(),
        borderColor: _headerRule(),
        borderWidth: FortalTokens.borderWidth1(),
        radius: FortalTokens.radius4(),
      ),
    )
    .lastBodyRow(
      BoxStyler().foregroundDecoration(
        BoxDecorationMix(border: BoxBorderMix.bottom(BorderSideMix.none)),
      ),
    );

const _fast = CurveAnimationConfig(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);

const _standard = CurveAnimationConfig(
  duration: FortalMotion.standard,
  curve: FortalMotion.easeStandard,
);

const _turn = SpringAnimationConfig(spring: FortalMotion.springSnappy);

bool _strong(BuildContext context) => FortalTheme.of(context).highContrast;

/// Header labels and the footer: gray 10, or gray 11 under high contrast.
final _mutedInk = ContextToken<Color>(
  (context) => (_strong(context) ? FortalTokens.gray11 : FortalTokens.gray10)
      .resolve(context),
);

/// The faint arrow of a hovered header: gray 10 at 60%, or gray 11 under high
/// contrast.
final _hintInk = ContextToken<Color>(
  (context) => _strong(context)
      ? FortalTokens.gray11.resolve(context)
      : FortalTokens.gray10.resolve(context).withValues(alpha: 0.6),
);

/// The frame and header rule: gray 7, or gray 10 under high contrast.
final _headerRule = ContextToken<Color>(
  (context) => (_strong(context) ? FortalTokens.gray10 : FortalTokens.gray7)
      .resolve(context),
);

/// The rule between rows: gray 6, or gray 10 under high contrast.
final _bodyRule = ContextToken<Color>(
  (context) => (_strong(context) ? FortalTokens.gray10 : FortalTokens.gray6)
      .resolve(context),
);

/// The sorted column's tint: the foreground at the alpha that lays gray 3
/// over the surface, so row hover and selection still show through it.
final _columnTint = ContextToken<Color>((context) {
  final surface = FortalTokens.colorSurface.resolve(context);
  final muted = FortalTokens.gray3.resolve(context);
  final ink = FortalTokens.gray12.resolve(context);
  final alpha = ((surface.r - muted.r) / (surface.r - ink.r)).clamp(0.0, 1.0);
  return ink.withValues(alpha: alpha);
});

/// 3% of the foreground over the surface.
final _hoverFill = ContextToken<Color>(
  (context) => mixOklabPremultiplied(
    FortalTokens.colorSurface.resolve(context),
    FortalTokens.gray12.resolve(context),
    0.03,
  ),
);

/// 8% of the accent over the surface; 11% when hovered.
final _selectedFill = _accentOver(0.08);
final _selectedHover = _accentOver(0.11);

ContextToken<Color> _accentOver(double amount) => ContextToken<Color>(
  (context) => mixOklabPremultiplied(
    FortalTokens.colorSurface.resolve(context),
    FortalTokens.accent9.resolve(context),
    amount,
  ),
);

/// 44px, and never narrower than the touch target its checkbox needs.
final _selectionColumn = ContextToken<double>(
  (context) => math.max(
    44 * FortalTheme.of(context).scaling.factor,
    FortalTokens.touchTargetMin.resolve(context),
  ),
);

/// [value] pixels at the theme's scaling. One token per value, so equal
/// recipes stay equal.
ContextToken<double> _pixels(double value) => _pixelTokens.putIfAbsent(
  value,
  () => ContextToken<double>(
    (context) => value * FortalTheme.of(context).scaling.factor,
  ),
);

final _pixelTokens = <double, ContextToken<double>>{};

/// The Fortal data table: [fortalDataTableStyle] over [RemixDataTable], with
/// one arrow for every sort state so a flipped sort turns it.
class FortalDataTable<T> extends StatelessWidget {
  const FortalDataTable({
    super.key,
    this.size = .size2,
    this.variant = .surface,
    this.style = const DataTableStyler.create(),
    required this.rows,
    required this.columns,
    this.semanticLabel,
    this.sort,
    this.onSortChanged,
    this.rowId,
    this.selectedRowIds = const {},
    this.onSelectionChanged,
    this.totalRows,
    this.pageIndex = 0,
    this.pageSize = 10,
    this.pageSizeOptions = const [10, 20, 50],
    this.onPageChanged,
    this.onPageSizeChanged,
    this.minimumWidth = 0,
    this.emptyBuilder,
    this.footerBuilder,
    this.labels = const RemixDataTableLabels(),
    this.pageRangeFormatter = remixDefaultDataTablePageRangeFormatter,
    this.sortableIcon = RemixIcons.arrowUp,
    this.sortAscendingIcon = RemixIcons.arrowUp,
    this.sortDescendingIcon = RemixIcons.arrowUp,
    this.previousPageIcon,
    this.nextPageIcon,
  });

  /// A panel with a 1px frame and a tinted header.
  const FortalDataTable.surface({
    super.key,
    this.size = .size2,
    this.style = const DataTableStyler.create(),
    required this.rows,
    required this.columns,
    this.semanticLabel,
    this.sort,
    this.onSortChanged,
    this.rowId,
    this.selectedRowIds = const {},
    this.onSelectionChanged,
    this.totalRows,
    this.pageIndex = 0,
    this.pageSize = 10,
    this.pageSizeOptions = const [10, 20, 50],
    this.onPageChanged,
    this.onPageSizeChanged,
    this.minimumWidth = 0,
    this.emptyBuilder,
    this.footerBuilder,
    this.labels = const RemixDataTableLabels(),
    this.pageRangeFormatter = remixDefaultDataTablePageRangeFormatter,
    this.sortableIcon = RemixIcons.arrowUp,
    this.sortAscendingIcon = RemixIcons.arrowUp,
    this.sortDescendingIcon = RemixIcons.arrowUp,
    this.previousPageIcon,
    this.nextPageIcon,
  }) : variant = FortalDataTableVariant.surface;

  /// No panel or frame: rows on the page.
  const FortalDataTable.ghost({
    super.key,
    this.size = .size2,
    this.style = const DataTableStyler.create(),
    required this.rows,
    required this.columns,
    this.semanticLabel,
    this.sort,
    this.onSortChanged,
    this.rowId,
    this.selectedRowIds = const {},
    this.onSelectionChanged,
    this.totalRows,
    this.pageIndex = 0,
    this.pageSize = 10,
    this.pageSizeOptions = const [10, 20, 50],
    this.onPageChanged,
    this.onPageSizeChanged,
    this.minimumWidth = 0,
    this.emptyBuilder,
    this.footerBuilder,
    this.labels = const RemixDataTableLabels(),
    this.pageRangeFormatter = remixDefaultDataTablePageRangeFormatter,
    this.sortableIcon = RemixIcons.arrowUp,
    this.sortAscendingIcon = RemixIcons.arrowUp,
    this.sortDescendingIcon = RemixIcons.arrowUp,
    this.previousPageIcon,
    this.nextPageIcon,
  }) : variant = FortalDataTableVariant.ghost;

  /// The cell padding, row heights and text size.
  final FortalDataTableSize size;

  /// The framed panel or bare rows.
  final FortalDataTableVariant variant;

  /// Merged last into the recipe.
  final DataTableStyler style;

  final List<T> rows;

  final List<RemixDataTableColumn<T>> columns;

  final String? semanticLabel;

  final RemixDataTableSort? sort;

  final ValueChanged<RemixDataTableSort>? onSortChanged;

  final Object Function(T row)? rowId;

  final Set<Object> selectedRowIds;

  final ValueChanged<Set<Object>>? onSelectionChanged;

  final int? totalRows;

  final int pageIndex;

  final int pageSize;

  final List<int> pageSizeOptions;

  final ValueChanged<int>? onPageChanged;

  final ValueChanged<int>? onPageSizeChanged;

  final double minimumWidth;

  final WidgetBuilder? emptyBuilder;

  final WidgetBuilder? footerBuilder;

  final RemixDataTableLabels labels;

  final RemixDataTablePageRangeFormatter pageRangeFormatter;

  /// The sort arrow. One arrow for all three states turns, rather than
  /// swaps, when the direction flips.
  final IconData? sortableIcon;

  final IconData? sortAscendingIcon;

  final IconData? sortDescendingIcon;

  final IconData? previousPageIcon;

  final IconData? nextPageIcon;

  @override
  Widget build(BuildContext _) {
    return RemixDataTable<T>(
      style: fortalDataTableStyle(size: size, variant: variant, style: style),
      rows: rows,
      columns: columns,
      semanticLabel: semanticLabel,
      sort: sort,
      onSortChanged: onSortChanged,
      rowId: rowId,
      selectedRowIds: selectedRowIds,
      onSelectionChanged: onSelectionChanged,
      totalRows: totalRows,
      pageIndex: pageIndex,
      pageSize: pageSize,
      pageSizeOptions: pageSizeOptions,
      onPageChanged: onPageChanged,
      onPageSizeChanged: onPageSizeChanged,
      minimumWidth: minimumWidth,
      emptyBuilder: emptyBuilder,
      footerBuilder: footerBuilder,
      labels: labels,
      pageRangeFormatter: pageRangeFormatter,
      sortableIcon: sortableIcon,
      sortAscendingIcon: sortAscendingIcon,
      sortDescendingIcon: sortDescendingIcon,
      previousPageIcon: previousPageIcon,
      nextPageIcon: nextPageIcon,
    );
  }
}

/// The count line a selectable [FortalDataTable] can show as its
/// `footerBuilder`: `N rows` at rest, or `N selected` in ink beside a quiet
/// Clear selection button once anything is selected. The count swaps with a
/// short rise when it changes.
///
/// The labels are the caller's, so a localized table passes its own.
class FortalDataTableSelectionFooter extends StatelessWidget {
  const FortalDataTableSelectionFooter({
    super.key,
    required this.selected,
    required this.total,
    required this.onClear,
    this.rowsLabel = 'rows',
    this.selectedLabel = 'selected',
    this.clearLabel = 'Clear selection',
  });

  /// How many rows are selected.
  final int selected;

  /// How many rows the table has.
  final int total;

  /// Clears the selection.
  final VoidCallback onClear;

  final String rowsLabel;
  final String selectedLabel;
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    final active = selected > 0;
    final style = DefaultTextStyle.of(context).style;

    return Box(
      style: BoxStyler()
          .constraints(.minHeight(_pixels(44)()))
          .padding(
            .directional(
              start: FortalTokens.space4(),
              end: FortalTokens.space2(),
            ),
          )
          .foregroundDecoration(
            BoxDecorationMix(
              border: BoxBorderMix.top(
                BorderSideMix(
                  color: _headerRule(),
                  width: FortalTokens.borderWidth1(),
                ),
              ),
            ),
          ),
      child: Row(
        children: [
          FortalTextSwap(
            active ? '$selected $selectedLabel' : '$total $rowsLabel',
            style: active
                ? style.copyWith(color: FortalTokens.gray12.resolve(context))
                : style,
          ),
          const Spacer(),
          if (active)
            RemixButton(
              label: clearLabel,
              onPressed: onClear,
              style: ButtonStyler()
                  .constraints(.minHeight(_pixels(30)()))
                  .padding(.horizontal(FortalTokens.space3()))
                  .borderRadius(.all(FortalTokens.radius4()))
                  .color(const Color(0x00000000))
                  .label(
                    TextStyler(style: FortalTokens.text2.mix())
                        .fontWeight(FortalTokens.fontWeightMedium())
                        .color(FortalTokens.gray12()),
                  )
                  .onHovered(.color(FortalTokens.gray3()))
                  .onFocusVisible(.containerEffects(fortalFocusOutline()))
                  .animate(_fast),
            ),
        ],
      ),
    );
  }
}

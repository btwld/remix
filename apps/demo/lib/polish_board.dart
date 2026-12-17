import 'dart:math' as math;
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:mix_chart/mix_chart.dart';
import 'package:remix/remix.dart';
import 'ui/ui.dart';
import 'helpers/catalog.dart';
import 'components/button.dart' as button;
import 'components/icon_button.dart' as icon_button;
import 'components/toggle.dart' as toggle;
import 'components/toggle_group.dart' as toggle_group;
import 'components/tabs.dart' as tabs;
import 'components/link.dart' as link;
import 'components/breadcrumbs.dart' as breadcrumbs;
import 'components/checkbox.dart' as checkbox;
import 'components/number_field.dart' as number_field;
import 'components/radio.dart' as radio;
import 'components/rating.dart' as rating;
import 'components/switch.dart' as switch_story;
import 'components/slider.dart' as slider;
import 'components/select.dart' as select;
import 'components/multi_select.dart' as multi_select;
import 'components/combobox.dart' as combobox;
import 'components/segmented_control.dart' as segmented_control;
import 'components/textfield.dart' as textfield;
import 'components/search_field.dart' as search_field;
import 'components/textarea.dart' as textarea;
import 'components/card.dart' as card;
import 'components/surface.dart' as surface;
import 'components/accordion.dart' as accordion;
import 'components/disclosure.dart' as disclosure;
import 'components/data_table.dart' as data_table;
import 'components/data_list.dart' as data_list;
import 'components/divider.dart' as divider;
import 'components/text.dart' as text;
import 'components/heading.dart' as heading;
import 'components/code.dart' as code;
import 'components/kbd.dart' as kbd;
import 'components/avatar.dart' as avatar;
import 'components/avatar_group.dart' as avatar_group;
import 'components/badge.dart' as badge;
import 'components/callout.dart' as callout;
import 'components/progress.dart' as progress;
import 'components/spinner.dart' as spinner;
import 'components/dialog.dart' as dialog;

/// Fortal's review playground. All authored sizes and variants, in both modes.
/// `group` and `accent` also make deterministic, focused visual captures easy.
class FortalPolishBoard extends StatefulWidget {
  const FortalPolishBoard({
    super.key,
    this.initialAccent = .orla,
    this.initialGroup = 'All',
  });
  final FortalAccentColor initialAccent;
  final String initialGroup;
  @override
  State<FortalPolishBoard> createState() => _FortalPolishBoardState();
}

class _FortalPolishBoardState extends State<FortalPolishBoard> {
  late FortalAccentColor accent = widget.initialAccent;
  late String group = widget.initialGroup;
  String state = 'Live';
  bool grid = true;

  @override
  Widget build(BuildContext context) => WidgetsApp(
    debugShowCheckedModeBanner: false,
    title: 'Fortal · polish board',
    color: const Color(0xfffaf9f6),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    ),
    builder: (context, child) => FortalTheme(mode: .light, child: child!),
    home: Column(
      children: [
        const FortalAppBar(title: 'Fortal · polish board'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 24,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FortalSelect<FortalAccentColor>(
                semanticLabel: 'Palette',
                trigger: const RemixSelectTrigger(placeholder: 'Palette'),
                selectedValue: accent,
                items: [
                  for (final value in FortalAccentColor.values)
                    RemixSelectItem(value: value, label: paletteLabel(value)),
                ],
                onChanged: (value) => setState(() => accent = value!),
              ),
              FortalSelect<String>(
                semanticLabel: 'Component group',
                trigger: const RemixSelectTrigger(placeholder: 'Group'),
                selectedValue: group,
                items: [
                  for (final value in ['All', ...polishGroups])
                    RemixSelectItem(value: value, label: value),
                ],
                onChanged: (value) => setState(() => group = value!),
              ),
              FortalSelect<String>(
                semanticLabel: 'Interaction state',
                trigger: const RemixSelectTrigger(placeholder: 'State'),
                selectedValue: state,
                items: [
                  for (final value in [
                    'Live',
                    'Hovered',
                    'Pressed',
                    'Focused',
                    'Disabled',
                  ])
                    RemixSelectItem(value: value, label: value),
                ],
                onChanged: (value) => setState(() => state = value!),
              ),
              FortalToggle(
                label: '4 px grid',
                selected: grid,
                onChanged: (value) => setState(() => grid = value),
              ),
              const FortalText(
                'Check padding · icon / gap · text centering · ≥40 px targets',
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 1600,
                child: FortalPolishContents(
                  accent: accent,
                  group: group,
                  grid: grid,
                  states: switch (state) {
                    'Hovered' => {WidgetState.hovered},
                    'Pressed' => {WidgetState.pressed},
                    'Focused' => {WidgetState.focused},
                    'Disabled' => {WidgetState.disabled},
                    _ => const {},
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

String paletteLabel(FortalAccentColor value) => switch (value) {
  .orla => 'Orla',
  .ceu => 'Céu',
  _ => '${value.name[0].toUpperCase()}${value.name.substring(1)}',
};
const polishGroups = <String>[
  'Actions',
  'Inputs',
  'Calendars',
  'Containers',
  'Typography',
  'Feedback',
  'Layers',
  'Layout',
];

typedef _Family = ({String id, String group, WidgetBuilder build});
final _families = <_Family>[
  (id: 'button', group: 'Actions', build: button.buildButtonCatalogUseCase),
  (
    id: 'icon_button',
    group: 'Actions',
    build: icon_button.buildIconButtonCatalogUseCase,
  ),
  (id: 'toggle', group: 'Actions', build: toggle.buildToggleCatalogUseCase),
  (
    id: 'toggle_group',
    group: 'Actions',
    build: toggle_group.buildToggleGroupCatalogUseCase,
  ),
  (id: 'tabs', group: 'Actions', build: tabs.buildTabsCatalogUseCase),
  (id: 'link', group: 'Actions', build: link.buildLinkCatalogUseCase),
  (id: 'action_button', group: 'Actions', build: _actionButtonMatrix),
  (id: 'copy_button', group: 'Actions', build: _copyButtonMatrix),
  (id: 'split_button', group: 'Actions', build: _splitButtonMatrix),
  (id: 'pagination', group: 'Actions', build: _paginationMatrix),
  (id: 'button_group', group: 'Actions', build: _buttonGroupMatrix),
  (
    id: 'breadcrumbs',
    group: 'Actions',
    build: breadcrumbs.buildBreadcrumbsCatalogUseCase,
  ),
  (
    id: 'checkbox',
    group: 'Inputs',
    build: checkbox.buildCheckboxCatalogUseCase,
  ),
  (id: 'radio', group: 'Inputs', build: radio.buildRadioCatalogUseCase),
  (id: 'rating', group: 'Inputs', build: rating.buildRatingCatalogUseCase),
  (id: 'color_picker', group: 'Inputs', build: _colorPickerMatrix),
  (
    id: 'switch',
    group: 'Inputs',
    build: switch_story.buildSwitchCatalogUseCase,
  ),
  (id: 'calendar', group: 'Calendars', build: _calendarMatrix),
  (id: 'range_calendar', group: 'Calendars', build: _rangeCalendarMatrix),
  (id: 'date_picker', group: 'Calendars', build: _datePickerMatrix),
  (id: 'date_range_picker', group: 'Calendars', build: _dateRangePickerMatrix),
  (id: 'slider', group: 'Inputs', build: slider.buildSliderCatalogUseCase),
  (
    id: 'range_slider',
    group: 'Inputs',
    build: slider.buildRangeSliderCatalogUseCase,
  ),
  (id: 'select', group: 'Inputs', build: select.buildSelectCatalogUseCase),
  (
    id: 'multi_select',
    group: 'Inputs',
    build: multi_select.buildMultiSelectCatalogUseCase,
  ),
  (
    id: 'combobox',
    group: 'Inputs',
    build: combobox.buildComboboxCatalogUseCase,
  ),
  (
    id: 'segmented_control',
    group: 'Inputs',
    build: segmented_control.buildSegmentedControlCatalogUseCase,
  ),
  (
    id: 'textfield',
    group: 'Inputs',
    build: textfield.buildTextFieldCatalogUseCase,
  ),
  (
    id: 'search_field',
    group: 'Inputs',
    build: search_field.buildSearchFieldCatalogUseCase,
  ),
  (id: 'password_field', group: 'Inputs', build: _passwordFieldMatrix),
  (id: 'tag_input', group: 'Inputs', build: _tagInputMatrix),
  (
    id: 'number_field',
    group: 'Inputs',
    build: number_field.buildNumberFieldCatalogUseCase,
  ),
  (
    id: 'textarea',
    group: 'Inputs',
    build: textarea.buildTextAreaCatalogUseCase,
  ),
  (id: 'card', group: 'Containers', build: card.buildCardCatalogUseCase),
  (
    id: 'surface',
    group: 'Containers',
    // An inverse surface nests a complete FortalTheme, which restores the
    // theme's own text tokens, so the review typeface is applied again inside.
    build: (context) => surface.surfaceCatalog(
      content: (child) => PolishTypography(
        fontFamily: PolishTypography.familyOf(context),
        child: child,
      ),
    ),
  ),
  (
    id: 'accordion',
    group: 'Containers',
    build: accordion.buildAccordionCatalogUseCase,
  ),
  (
    id: 'disclosure',
    group: 'Containers',
    build: disclosure.buildDisclosureCatalogUseCase,
  ),
  (
    id: 'data_table',
    group: 'Containers',
    build: data_table.buildDataTableCatalogUseCase,
  ),
  (
    id: 'data_list',
    group: 'Containers',
    build: data_list.buildDataListCatalogUseCase,
  ),
  (
    id: 'divider',
    group: 'Containers',
    build: divider.buildDividerCatalogUseCase,
  ),
  (id: 'text', group: 'Typography', build: text.buildTextCatalogUseCase),
  (
    id: 'heading',
    group: 'Typography',
    build: heading.buildHeadingCatalogUseCase,
  ),
  (id: 'code', group: 'Typography', build: code.buildCodeCatalogUseCase),
  (id: 'kbd', group: 'Typography', build: kbd.buildKbdCatalogUseCase),
  (id: 'avatar', group: 'Typography', build: avatar.buildAvatarCatalogUseCase),
  (
    id: 'avatar_group',
    group: 'Typography',
    build: avatar_group.buildAvatarGroupCatalogUseCase,
  ),
  (id: 'badge', group: 'Typography', build: badge.buildBadgeCatalogUseCase),
  (id: 'callout', group: 'Feedback', build: callout.buildCalloutCatalogUseCase),
  (
    id: 'progress',
    group: 'Feedback',
    build: progress.buildProgressCatalogUseCase,
  ),
  (id: 'spinner', group: 'Feedback', build: spinner.buildSpinnerCatalogUseCase),
  (id: 'dialog', group: 'Layers', build: dialog.buildDialogCatalogUseCase),

  (id: 'menu', group: 'Layers', build: _menuMatrix),
  (id: 'context_menu', group: 'Layers', build: _contextMenuMatrix),
  (id: 'bottom_sheet', group: 'Layers', build: _bottomSheetMatrix),
  (id: 'popover', group: 'Layers', build: _popoverMatrix),
  (id: 'tooltip', group: 'Layers', build: _tooltipMatrix),
  (id: 'toast', group: 'Feedback', build: _toastMatrix),
  (id: 'skeleton', group: 'Feedback', build: _skeletonMatrix),
  (id: 'stepper', group: 'Feedback', build: _stepperMatrix),
  (id: 'empty_state', group: 'Feedback', build: _emptyStateMatrix),
  (id: 'hover_card', group: 'Layers', build: _hoverCardMatrix),
  (id: 'drawer', group: 'Layers', build: _drawerMatrix),
  (id: 'time_picker', group: 'Inputs', build: _timePickerMatrix),
  (id: 'scroll_area', group: 'Layout', build: _scrollAreaMatrix),
  (id: 'file_dropzone', group: 'Inputs', build: _fileDropzoneMatrix),
  (id: 'app_bar', group: 'Layout', build: _appBarMatrix),
  (id: 'sidebar', group: 'Layout', build: _sidebarMatrix),
  (id: 'tree_view', group: 'Layout', build: _treeViewMatrix),
  (id: 'sidebar_layout', group: 'Layout', build: _sidebarLayoutMatrix),
  (id: 'resizable_panels', group: 'Layout', build: _resizablePanelsMatrix),
  (id: 'chart', group: 'Layout', build: _chartMatrix),
];

List<String> get polishFamilyIds => [for (final family in _families) family.id];

/// The exact review surface captured by the owned golden tests.
class FortalPolishContents extends StatelessWidget {
  const FortalPolishContents({
    super.key,
    this.accent = .orla,
    this.group = 'All',
    this.grid = true,
    this.fontFamily,
    this.states = const {},
  });
  final FortalAccentColor accent;
  final String group;
  final bool grid;
  final String? fontFamily;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final family in _families.where(
        (family) => group == 'All' || family.group == group,
      ))
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final dark in [false, true])
              Expanded(
                child: FortalTheme(
                  accent: accent,
                  mode: dark ? .dark : .light,
                  child: PolishTypography(
                    fontFamily: fontFamily,
                    child: Builder(
                      builder: (context) => ColoredBox(
                        color: FortalTokens.colorBackground.resolve(context),
                        child: CustomPaint(
                          painter: grid
                              ? _Grid(FortalTokens.gray8.resolve(context))
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FortalText(
                                  '${family.id.replaceAll('_', ' ')} · ${dark ? 'dark' : 'light'}',
                                  weight: .bold,
                                ),
                                const SizedBox(height: 16),
                                // A calendar contains mixed selected/disabled
                                // days. A blanket override erases those roles.
                                if (family.group == 'Calendars')
                                  _MatrixCells(
                                    matrix:
                                        family.build(context) as CatalogMatrix,
                                  )
                                else
                                  WidgetStateStyleOverride(
                                    states: states,
                                    child: Builder(
                                      builder: (context) => _MatrixCells(
                                        matrix:
                                            family.build(context)
                                                as CatalogMatrix,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    ],
  );
}

class _MatrixCells extends StatelessWidget {
  const _MatrixCells({required this.matrix});
  final CatalogMatrix matrix;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.min(matrix.cellWidth, constraints.maxWidth);
      return Wrap(
        spacing: 8,
        runSpacing: 16,
        children: [
          for (var row = 0; row < matrix.rows.length; row++)
            for (var column = 0; column < matrix.columns.length; column++)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FortalText(
                      [
                        matrix.rows[row],
                        matrix.columns[column],
                      ].where((label) => label.isNotEmpty).join(' / '),
                      size: .size1,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: matrix.cell(row, column),
                    ),
                  ],
                ),
              ),
        ],
      );
    },
  );
}

class _Grid extends CustomPainter {
  const _Grid(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: .07)
      ..strokeWidth = .5;
    for (var x = 0.0; x < size.width; x += 4) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_Grid oldDelegate) => color != oldDelegate.color;
}

Widget _actionButtonMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['idle', 'disabled'],
  cellWidth: 200,
  cell: (row, column) => FortalActionButton(
    label: 'Save changes',
    onAction: row == 0 ? () async {} : null,
  ),
);

Widget _copyButtonMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalCopyButtonVariant.values),
  rows: const ['label', 'icon only'],
  cellWidth: 140,
  cell: (row, column) => FortalCopyButton(
    value: 'npm i remix',
    variant: FortalCopyButtonVariant.values[column],
    iconOnly: row == 1,
  ),
);

Widget _splitButtonMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalSplitButtonVariant.values),
  rows: const ['enabled', 'disabled'],
  cellWidth: 220,
  cell: (row, column) => FortalSplitButton<String>(
    variant: FortalSplitButtonVariant.values[column],
    label: 'Deploy',
    enabled: row == 0,
    onPressed: () {},
    items: const [RemixMenuItem(value: 'preview', label: 'Deploy preview')],
  ),
);

Widget _paginationMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['first', 'middle'],
  cellWidth: 320,
  cell: (row, column) => FortalPagination(
    page: row == 0 ? 1 : 6,
    pageCount: 12,
    onPageChanged: (_) {},
  ),
);

Widget _passwordFieldMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['empty', 'helper'],
  cellWidth: 280,
  cell: (row, column) => FortalPasswordField(
    label: 'Password',
    hintText: 'Enter a password',
    helperText: row == 1 ? 'At least 12 characters.' : null,
  ),
);

Widget _buttonGroupMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalButtonGroupVariant.values),
  rows: const ['size 2', 'size 1', 'disabled'],
  cellWidth: 300,
  cell: (row, column) => FortalButtonGroup<String>(
    variant: FortalButtonGroupVariant.values[column],
    size: row == 1 ? .size1 : .size2,
    enabled: row != 2,
    items: [
      FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
      FortalButtonGroupItem(label: 'Rebase', onPressed: () {}),
    ],
    menuItems: const [RemixMenuItem(value: 'squash', label: 'Squash')],
  ),
);

Widget _resizablePanelsMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default', 'high contrast'],
  rows: const ['open', 'hidden pane'],
  cellWidth: 280,
  cell: (row, column) => SizedBox(
    height: 120,
    child: FortalResizablePanels(
      highContrast: column == 1,
      semanticLabel:
          '${FortalTheme.of(context).brightness.name} panels '
          '${row == 0 ? 'open' : 'hidden'} '
          '${column == 0 ? 'default' : 'high contrast'}',
      initialSizes: row == 0 ? const [1, 2] : const [0, 1],
      panels: const [
        RemixResizablePanel(
          semanticLabel: 'Folders',
          minSize: 60,
          collapsible: true,
          child: SizedBox.expand(),
        ),
        RemixResizablePanel(
          semanticLabel: 'Messages',
          minSize: 60,
          child: SizedBox.expand(),
        ),
      ],
    ),
  ),
);

Widget _tagInputMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['tags', 'empty'],
  cellWidth: 280,
  cell: (row, column) => FortalTagInput(
    label: 'Topics',
    hintText: 'Add a tag',
    value: row == 0 ? const ['design', 'flutter'] : const [],
    onChanged: (_) {},
  ),
);

Widget _stepperMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['horizontal', 'vertical'],
  rows: const ['in progress', 'error'],
  cellWidth: 520,
  cell: (row, column) => FortalStepper(
    current: 1,
    orientation: column == 0 ? Axis.horizontal : Axis.vertical,
    steps: row == 0
        ? const [
            FortalStep(label: 'Account', description: 'Your details'),
            FortalStep(label: 'Workspace', description: 'Name and region'),
            FortalStep(label: 'Invite', description: 'Add teammates'),
          ]
        : const [
            FortalStep(label: 'Account', description: 'Your details'),
            FortalStep(label: 'Workspace', error: 'Name is taken'),
            FortalStep(label: 'Invite', description: 'Add teammates'),
          ],
  ),
);

Widget _emptyStateMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['plain', 'action'],
  cellWidth: 360,
  cell: (row, column) => FortalEmptyState(
    title: 'No projects yet',
    body: 'Create a project to start tracking work.',
    action: row == 1
        ? FortalButton(label: 'New project', onPressed: () {})
        : null,
  ),
);

Widget _hoverCardMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: noRowAxis,
  cellWidth: 320,
  cell: (row, column) => FortalHoverCard(
    content: const FortalHoverCardProfile(
      name: 'Ana Souza',
      role: 'Product designer, Payments',
      bio: 'Leads checkout and billing design.',
      stats: [
        FortalHoverCardStat(value: '12', label: 'Projects'),
        FortalHoverCardStat(value: '148', label: 'Reviews'),
      ],
      meta: Text('Lisbon, 10:42 local time'),
    ),
    child: FortalButton.outline(label: 'Hover for card', onPressed: () {}),
  ),
);

Widget _drawerMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['right'],
  rows: noRowAxis,
  cellWidth: 200,
  cell: (row, column) => Builder(
    builder: (context) => FortalButton.outline(
      label: 'Open drawer',
      onPressed: () => showFortalDrawer<void>(
        context: context,
        barrierLabel: 'Dismiss',
        builder: (context) => FortalDrawer(
          title: 'Filters',
          description: 'Narrow the list of invoices.',
          onClose: () => Navigator.of(context).pop(),
          closeLabel: 'Close drawer',
          child: const Text('Status, owner and date range.'),
        ),
      ),
    ),
  ),
);

Widget _timePickerMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['12h', '24h'],
  rows: noRowAxis,
  cellWidth: 240,
  cell: (row, column) => FortalTimePicker(
    label: 'Start time',
    description: 'Every 15 minutes.',
    value: const FortalTime(9, 0),
    format: column == 1
        ? FortalTimeFormat.twentyFourHour
        : FortalTimeFormat.twelveHour,
    onChanged: (_) {},
  ),
);

Widget _scrollAreaMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['auto', 'always'],
  rows: noRowAxis,
  cellWidth: 240,
  cell: (row, column) => _ScrollAreaCell(always: column == 1),
);

class _ScrollAreaCell extends StatefulWidget {
  const _ScrollAreaCell({required this.always});

  final bool always;

  @override
  State<_ScrollAreaCell> createState() => _ScrollAreaCellState();
}

class _ScrollAreaCellState extends State<_ScrollAreaCell> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    height: 140,
    child: FortalScrollArea(
      controller: _controller,
      scrollbars: widget.always ? .always : .auto,
      child: ListView(
        controller: _controller,
        children: [
          for (var i = 1; i <= 12; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('Invoice $i'),
            ),
        ],
      ),
    ),
  );
}

Widget _fileDropzoneMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['empty', 'files'],
  cellWidth: 420,
  cell: (row, column) => FortalFileDropzone(
    onPressed: () {},
    note: 'Up to 5 files',
    onRemove: (_) {},
    files: row == 0
        ? const []
        : const [
            FortalDropzoneFile(
              id: 'a',
              name: 'brief.pdf',
              size: '2.4 MB',
              status: FortalDropzoneFileStatus.uploading,
              progress: 0.4,
            ),
            FortalDropzoneFile(
              id: 'b',
              name: 'video.mov',
              size: '48 MB',
              status: FortalDropzoneFileStatus.failed,
              error: 'Connection lost',
            ),
          ],
  ),
);

Widget _menuMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalMenuSize.values),
  rows: labelsOf(FortalMenuVariant.values),
  cellWidth: 280,
  cell: (row, column) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      FortalMenu<String>(
        size: FortalMenuSize.values[column],
        variant: FortalMenuVariant.values[row],
        trigger: const RemixMenuTrigger(label: 'Open menu'),
        items: const [
          RemixMenuItem(value: 'edit', label: 'Edit'),
          RemixMenuItem(value: 'archive', label: 'Archive'),
        ],
      ),
      Builder(
        builder: (context) {
          final spec = fortalMenuStyle(
            size: FortalMenuSize.values[column],
            variant: FortalMenuVariant.values[row],
          ).build(context).spec;
          return FlexBox(
            styleSpec: spec.overlay,
            children: [
              for (final label in ['Edit', 'Archive'])
                FlexBox(
                  styleSpec: spec.item.spec.container,
                  children: [
                    StyledText(label, styleSpec: spec.item.spec.label),
                  ],
                ),
            ],
          );
        },
      ),
    ],
  ),
);
Widget _bottomSheetMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default', 'high contrast'],
  rows: noRowAxis,
  cellWidth: 320,
  cell: (row, column) => SizedBox(
    height: 240,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: FortalBottomSheet(
        highContrast: column == 1,
        modal: false,
        title: 'Trip details',
        description: 'Lisbon to Porto, Friday',
        onClose: () {},
        closeLabel: 'Close',
        child: const Text('Departs 09:10 from Santa Apolonia.'),
      ),
    ),
  ),
);

Widget _contextMenuMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: const ['rows'],
  cellWidth: 280,
  cell: (row, column) => FortalContextMenu<String>(
    items: [
      const RemixMenuItem(value: 'copy', label: 'Copy'),
      RemixMenuItem(
        value: 'delete',
        label: 'Delete',
        style: fortalContextMenuItemStyle(destructive: true),
      ),
    ],
    child: Builder(
      builder: (context) {
        final spec = fortalContextMenuStyle().build(context).spec;
        final destructive = fortalContextMenuItemStyle(
          destructive: true,
        ).build(context).spec;
        return FlexBox(
          styleSpec: spec.overlay,
          children: [
            for (final (label, item) in [
              ('Copy', spec.item.spec),
              ('Delete', destructive),
            ])
              FlexBox(
                styleSpec: item.container,
                children: [StyledText(label, styleSpec: item.label)],
              ),
          ],
        );
      },
    ),
  ),
);

Widget _popoverMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalPopoverSize.values),
  rows: noRowAxis,
  cellWidth: 320,
  cell: (row, column) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      FortalPopover(
        size: FortalPopoverSize.values[column],
        popoverChild: const FortalText('Popover content'),
        child: FortalButton.outline(label: 'Open popover', onPressed: () {}),
      ),
      Builder(
        builder: (context) => Box(
          styleSpec: fortalPopoverStyle(
            size: FortalPopoverSize.values[column],
          ).build(context).spec.container,
          child: const FortalText('Floating panel'),
        ),
      ),
    ],
  ),
);
Widget _tooltipMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: noRowAxis,
  cellWidth: 320,
  cell: (row, column) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      FortalTooltip(
        tooltipChild: const Text('Helpful context'),
        child: FortalButton.outline(
          label: 'Hover for tooltip',
          onPressed: () {},
        ),
      ),
      Builder(
        builder: (context) {
          final spec = fortalTooltipStyle().build(context).spec;
          return Box(
            styleSpec: spec.container,
            child: StyledText('Helpful context', styleSpec: spec.label),
          );
        },
      ),
    ],
  ),
);
Widget _toastMatrix(BuildContext context) => CatalogMatrix(
  columns: labelsOf(FortalToastSize.values),
  rows: labelsOf(FortalToastVariant.values),
  cellWidth: 352,
  cell: (row, column) => FortalToast(
    size: FortalToastSize.values[column],
    variant: FortalToastVariant.values[row],
    title: 'Draft saved',
    description: 'Ready when you are.',
    onDismiss: () {},
    dismissLabel: 'Dismiss',
  ),
);
Widget _skeletonMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['loading', 'loaded'],
  rows: noRowAxis,
  cell: (row, column) => FortalSkeleton(
    loading: column == 0,
    child: const FortalText('Your workspace is ready'),
  ),
);
Widget _appBarMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default'],
  rows: noRowAxis,
  cellWidth: 700,
  cell: (row, column) => const FortalAppBar(title: 'Workspace'),
);
const _sections = <RemixSidebarSection<String>>[
  RemixSidebarSection(
    label: 'Workspace',
    destinations: [
      RemixSidebarDestination(
        value: 'home',
        label: 'Overview',
        icon: Icons.home_outlined,
      ),
      RemixSidebarDestination(
        value: 'team',
        label: 'Team',
        icon: Icons.people_outline,
      ),
      RemixSidebarDestination(
        value: 'disabled',
        label: 'Unavailable',
        icon: Icons.lock_outline,
        enabled: false,
      ),
    ],
  ),
];
Widget _sidebarMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['expanded', 'collapsed'],
  rows: noRowAxis,
  cellWidth: 280,
  cell: (row, column) => SizedBox(
    width: column == 0 ? 256 : 72,
    height: 260,
    child: FortalSidebar<String>(
      collapsed: column == 1,
      semanticLabel:
          '${FortalTheme.of(context).brightness.name} sidebar ${column == 0 ? 'expanded' : 'collapsed'}',
      sections: _sections,
      selectedValue: 'home',
      onSelected: (_) {},
    ),
  ),
);
const _treeNodes = [
  RemixTreeNode(
    value: 'src',
    label: 'src',
    children: [
      RemixTreeNode(
        value: 'components',
        label: 'components',
        children: [
          RemixTreeNode(value: 'button', label: 'button.dart'),
          RemixTreeNode(value: 'dialog', label: 'dialog.dart'),
        ],
      ),
      RemixTreeNode(value: 'app', label: 'app.dart'),
    ],
  ),
  RemixTreeNode(value: 'readme', label: 'README'),
  RemixTreeNode(value: 'license', label: 'LICENSE', enabled: false),
];

Widget _treeViewMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['default', 'high contrast'],
  rows: noRowAxis,
  cellWidth: 280,
  cell: (row, column) => FortalTreeView<String>(
    highContrast: column == 1,
    semanticLabel:
        '${FortalTheme.of(context).brightness.name} tree ${column == 0 ? 'default' : 'high contrast'}',
    nodes: _treeNodes,
    expanded: const {'src', 'components'},
    selected: 'dialog',
    onExpandedChanged: (_) {},
    onSelected: (_) {},
  ),
);
Widget _sidebarLayoutMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['wide', 'compact'],
  rows: noRowAxis,
  cellWidth: 700,
  cell: (row, column) => SizedBox(
    width: 680,
    height: 280,
    child: FortalSidebarLayout(
      compactBreakpoint: column == 0 ? 600 : 720,
      sidebar: FortalSidebar<String>(
        semanticLabel:
            '${FortalTheme.of(context).brightness.name} layout ${column == 0 ? 'wide' : 'compact'}',
        sections: _sections,
        selectedValue: 'home',
        onSelected: (_) {},
      ),
      header: const FortalAppBar(title: 'Overview'),
      body: const Center(child: FortalText('Workspace content')),
    ),
  ),
);
Widget _chartMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['line', 'bar', 'pie'],
  rows: noRowAxis,
  cellWidth: 352,
  cell: (row, column) => SizedBox(
    width: 320,
    height: 200,
    child: switch (column) {
      0 => FortalLineChart(
        showMarkers: true,
        series: [
          LineSeries(
            id: 'revenue',
            label: 'Revenue',
            points: [
              ChartPoint(id: 'one', x: 0, y: 12),
              ChartPoint(id: 'two', x: 1, y: 24),
              ChartPoint(id: 'three', x: 2, y: 18),
            ],
          ),
        ],
      ),
      1 => FortalBarChart(
        groups: [
          BarGroup(
            id: 'q1',
            label: 'Q1',
            bars: [BarValue(id: 'a', label: 'Actual', toY: 24)],
          ),
          BarGroup(
            id: 'q2',
            label: 'Q2',
            bars: [BarValue(id: 'a', label: 'Actual', toY: 36)],
          ),
        ],
      ),
      _ => FortalPieChart(
        slices: [
          PieSlice(id: 'one', label: 'Direct', value: 60),
          PieSlice(id: 'two', label: 'Search', value: 40),
        ],
      ),
    },
  ),
);

/// Optional, deterministic typeface for the review captures only.
/// Production Fortal retains the application's font selection.
class PolishTypography extends StatelessWidget {
  const PolishTypography({super.key, this.fontFamily, required this.child});
  final String? fontFamily;
  final Widget child;

  /// The review typeface of the nearest board, or null outside one.
  static String? familyOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PolishFont>()?.family;

  @override
  Widget build(BuildContext context) {
    final fontFamily = this.fontFamily;
    if (fontFamily == null) return child;
    return _PolishFont(
      family: fontFamily,
      child: MixScope.inherit(
        textStyles: {
          for (final token in [
            FortalTokens.text1,
            FortalTokens.text2,
            FortalTokens.text3,
            FortalTokens.text4,
            FortalTokens.text5,
            FortalTokens.text6,
            FortalTokens.text7,
            FortalTokens.text8,
            FortalTokens.text9,
            FortalTokens.avatarFallback1One,
            FortalTokens.avatarFallback1Two,
            FortalTokens.avatarFallback2One,
            FortalTokens.avatarFallback2Two,
            FortalTokens.avatarFallback3One,
            FortalTokens.avatarFallback3Two,
            FortalTokens.avatarFallback4One,
            FortalTokens.avatarFallback4Two,
            FortalTokens.avatarFallback5,
            FortalTokens.avatarFallback6,
            FortalTokens.avatarFallback7,
            FortalTokens.avatarFallback8,
            FortalTokens.avatarFallback9,
          ])
            token: token.resolve(context).copyWith(fontFamily: fontFamily),
        },
        // A nested FortalTheme, such as a per-member accent, resolves its
        // own tokens without the overrides above; text that inherits the
        // ambient style still takes this family.
        child: DefaultTextStyle.merge(
          style: TextStyle(fontFamily: fontFamily),
          child: child,
        ),
      ),
    );
  }
}

class _PolishFont extends InheritedWidget {
  const _PolishFont({required this.family, required super.child});
  final String family;
  @override
  bool updateShouldNotify(_PolishFont oldWidget) => family != oldWidget.family;
}

// Calendar families expose a single size and recipe. Review enabled/disabled
// inline selection, and both value/placeholder states of the closed fields.
final _boardToday = DateTime(2026, 11, 6);
final _boardRange = CivilDateRange(
  start: DateTime(2026, 11, 10),
  end: DateTime(2026, 11, 13),
);
CatalogMatrix _colorPickerMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['Default', 'High contrast'],
  rows: const ['Opaque', 'Translucent'],
  cellWidth: 320,
  cell: (row, column) => FortalColorPicker(
    semanticLabel: 'Color',
    highContrast: column == 1,
    value: HSVColor.fromAHSV(row == 0 ? 1 : 0.5, 223, 0.82, 1),
    swatches: const [
      Color(0xFF2F6BFF),
      Color(0xFF16A34A),
      Color(0xFFF59E0B),
      Color(0xFFFFFFFF),
    ],
    onChanged: (_) {},
  ),
);
CatalogMatrix _calendarMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['Default'],
  rows: const ['Selected', 'Disabled'],
  cellWidth: 340,
  cell: (row, _) => FortalCalendar(
    value: DateTime(2026, 11, 10),
    firstDate: DateTime(2025),
    lastDate: DateTime(2028),
    currentDate: _boardToday,
    enabled: row == 0,
    onChanged: (_) {},
  ),
);
CatalogMatrix _rangeCalendarMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['Default'],
  rows: const ['Committed range', 'Disabled'],
  cellWidth: 340,
  cell: (row, _) => FortalRangeCalendar(
    value: _boardRange,
    firstDate: DateTime(2025),
    lastDate: DateTime(2028),
    currentDate: _boardToday,
    enabled: row == 0,
    onChanged: (_) {},
  ),
);
CatalogMatrix _datePickerMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['Enabled', 'Disabled'],
  rows: const ['Value', 'Placeholder'],
  cellWidth: 300,
  cell: (row, column) => FortalDatePicker(
    value: row == 0 ? _boardToday : null,
    firstDate: DateTime(2025),
    lastDate: DateTime(2028),
    currentDate: _boardToday,
    enabled: column == 0,
    onChanged: (_) {},
  ),
);
CatalogMatrix _dateRangePickerMatrix(BuildContext context) => CatalogMatrix(
  columns: const ['Enabled', 'Disabled'],
  rows: const ['Value', 'Placeholder'],
  cellWidth: 340,
  cell: (row, column) => FortalDateRangePicker(
    value: row == 0 ? _boardRange : null,
    firstDate: DateTime(2025),
    lastDate: DateTime(2028),
    currentDate: _boardToday,
    enabled: column == 0,
    onChanged: (_) {},
  ),
);

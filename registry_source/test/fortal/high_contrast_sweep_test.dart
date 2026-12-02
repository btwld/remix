import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_chart/mix_chart.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/contrast.dart';

/// Every Fortal family's default cell under the theme's high contrast, light
/// and dark, measured from painted pixels.
///
/// The catalog lists the families, so a new family fails here until it has a
/// cell. Each cell is walked for what it painted:
///
/// - text: each paragraph's ink against the ground around it, at 4.5:1;
/// - icons: the same reading at 3:1;
/// - edges: each border side against the pixels just inside and just outside
///   it, at 3:1 unless the fill already separates the two by 3:1;
/// - rules and bars: borderless fills up to 12px thick against the pixels
///   beside them, at 3:1.
///
/// Thumbs, rings and painted marks have no generic reading here; the control
/// contrast render test names them one by one.
void main() {
  final catalog =
      jsonDecode(File('specs/fortal_catalog.json').readAsStringSync())
          as Map<String, dynamic>;
  final families = [
    for (final family in catalog['families'] as List)
      (family as Map<String, dynamic>)['id'] as String,
  ];

  test('every catalog family has a sweep cell', () {
    expect(_cells.keys.toSet(), families.toSet());
  });

  test('the allowlist names only live families and gives a reason', () {
    for (final MapEntry(key: family, value: entries) in _allowed.entries) {
      expect(families, contains(family));
      for (final reason in entries.values) {
        expect(reason.trim(), isNotEmpty);
      }
    }
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    for (final family in families) {
      testWidgets('$mode $family keeps its contrast floors', (tester) async {
        final build = _cells[family];
        if (build == null) return;
        final findings = await _measure(tester, build(), dark: dark);
        final allowed = _allowed[family] ?? const {};
        final failures = {
          for (final finding in findings)
            if (finding.ratio < finding.floor &&
                !allowed.keys.any(finding.label.startsWith))
              '$finding',
        };
        expect(failures, isEmpty, reason: failures.join('\n'));
        _used.addAll([
          for (final finding in findings)
            if (finding.ratio < finding.floor)
              for (final prefix in allowed.keys)
                if (finding.label.startsWith(prefix)) (family, prefix),
        ]);
      });
    }
  }

  test('every allowlist entry still hides a finding', () {
    for (final MapEntry(key: family, value: entries) in _allowed.entries) {
      for (final prefix in entries.keys) {
        expect(_used, contains((family, prefix)), reason: '$family: $prefix');
      }
    }
  });
}

final _used = <(String, String)>{};

/// Findings a family may keep, by label prefix, each with its reason.
const _allowed = <String, Map<String, String>>{
  'avatar_group': {
    'edge':
        'the 2px surface ring is the gap between overlapping faces; '
        'each face keeps its own fill and initials',
  },
  'tree_view': {
    'edge':
        'the theme switch does not lift this family yet; it joined the chain below the sweep (follow-up)',
  },
  'split_button': {
    'edge left':
        'the divider beside the menu half: the theme switch does not lift this family yet; it joined the chain below the sweep (follow-up)',
  },
  'stepper': {
    'mark':
        'the connector between markers: the theme switch does not lift this family yet; it joined the chain below the sweep (follow-up)',
  },
  'scroll_area': {
    'text "Invoice':
        'the bottom edge fade dims the row scrolled under it, as designed',
  },
  'file_dropzone': {
    'edge':
        'the zone and row frames: the theme switch does not lift this family yet; it joined the chain below the sweep (follow-up)',
    'mark':
        'the progress track and dashed outline: the theme switch does not lift this family yet; it joined the chain below the sweep (follow-up)',
  },
};

final _first = DateTime(2026);
final _last = DateTime(2027);
final _day = DateTime(2026, 11, 12);
final _range = CivilDateRange(
  start: DateTime(2026, 11, 10),
  end: DateTime(2026, 11, 12),
);

void _noop([Object? _]) {}

final _cells = <String, Widget Function()>{
  'avatar': () => const FortalAvatar(label: 'LF'),
  'avatar_group': () => const FortalAvatarGroup(
    members: [
      FortalAvatarGroupMember('Lia Fontes', initials: 'LF'),
      FortalAvatarGroupMember('Rita Sales', initials: 'RS'),
    ],
  ),
  'badge': () => const FortalBadge(label: 'New'),
  'breadcrumbs': () => FortalBreadcrumbs(
    items: [
      FortalBreadcrumbItem('Studio', onPressed: () {}),
      const FortalBreadcrumbItem('Projects'),
    ],
  ),
  'button': () => FortalButton(label: 'Save', onPressed: () {}),
  'callout': () => const FortalCallout(title: 'Heads up', text: 'Saved.'),
  'card': () => const FortalCard(child: FortalText('Card')),
  'checkbox': () =>
      FortalCheckbox(selected: false, label: 'Accept', onChanged: _noop),
  'data_table': () => FortalDataTable<String>(
    rows: const ['one', 'two'],
    columns: [
      RemixDataTableColumn<String>(
        id: 'name',
        label: 'Name',
        cellBuilder: (context, row) => FortalText(row),
      ),
    ],
  ),
  'dialog': () => const FortalDialog(title: 'Title', description: 'Body'),
  'divider': () => const SizedBox(width: 120, child: FortalDivider()),
  'menu': () => FortalMenu<String>(
    trigger: const RemixMenuTrigger(label: 'Options'),
    onSelected: _noop,
    items: const [RemixMenuItem(value: 'a', label: 'A')],
  ),
  'context_menu': () => FortalContextMenu<String>(
    onSelected: _noop,
    items: const [RemixMenuItem(value: 'copy', label: 'Copy')],
    child: const FortalText('Target'),
  ),
  'icon_button': () => FortalIconButton(
    icon: RemixIcons.plus,
    semanticLabel: 'Add',
    onPressed: () {},
  ),
  'multi_select': () => FortalMultiSelect<String>(
    trigger: const RemixSelectTrigger(placeholder: 'Select teams'),
    items: const [RemixSelectItem(value: 'design', label: 'Design')],
    selectedValues: const {'design'},
    onChanged: _noop,
  ),
  'number_field': () => FortalNumberField(value: 3, onChanged: _noop),
  'popover': () => const FortalPopover(
    popoverChild: FortalText('Panel'),
    child: FortalText('Open'),
  ),
  'progress': () =>
      const SizedBox(width: 160, child: FortalProgress(value: .4)),
  'radio': () => RemixRadioGroup<String>(
    groupValue: 'b',
    onChanged: _noop,
    child: const FortalRadio<String>(value: 'a', label: 'Option'),
  ),
  'rating': () => FortalRating(label: 'Rate', value: 3, onChanged: _noop),
  'select': () => FortalSelect<String>(
    trigger: const RemixSelectTrigger(placeholder: 'Pick one'),
    items: const [RemixSelectItem(value: 'a', label: 'A')],
    onChanged: _noop,
  ),
  'combobox': () => SizedBox(
    width: 240,
    child: FortalCombobox<String>(
      label: 'Team',
      optionsBuilder: (_) => const ['Design', 'Marketing'],
    ),
  ),
  'slider': () =>
      SizedBox(width: 160, child: FortalSlider(value: .4, onChanged: _noop)),
  'range_slider': () => SizedBox(
    width: 160,
    child: FortalRangeSlider(
      values: const [.25, .75],
      onChanged: _noop,
      semanticLabels: const ['Minimum', 'Maximum'],
    ),
  ),
  'spinner': () => const FortalSpinner(),
  'surface': () => const FortalSurface(child: FortalText('Surface')),
  'switch': () =>
      FortalSwitch(selected: false, label: 'Alerts', onChanged: _noop),
  'tabs': () => RemixTabs(
    selectedTabId: 'a',
    onChanged: _noop,
    child: const FortalTabBar(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FortalTab(tabId: 'a', label: 'Account'),
          FortalTab(tabId: 'b', label: 'Password'),
        ],
      ),
    ),
  ),
  'text_field': () => const SizedBox(
    width: 240,
    child: FortalTextField(label: 'Name', hintText: 'Your name'),
  ),
  'search_field': () => const SizedBox(
    width: 240,
    child: FortalSearchField(semanticLabel: 'Search', hintText: 'Search'),
  ),
  'tag_input': () => SizedBox(
    width: 240,
    child: FortalTagInput(
      label: 'Topics',
      hintText: 'Add a tag',
      value: const ['design'],
      onChanged: _noop,
    ),
  ),
  'skeleton': () =>
      const FortalSkeleton(child: SizedBox(width: 120, height: 16)),
  'segmented_control': () => FortalSegmentedControl<String>(
    items: const [
      RemixSegmentedControlItem(value: 'a', label: 'Day'),
      RemixSegmentedControlItem(value: 'b', label: 'Week'),
    ],
    selectedValue: 'a',
    onChanged: _noop,
  ),
  'text_area': () =>
      const SizedBox(width: 240, child: FortalTextArea(hintText: 'Notes')),
  'data_list': () => const FortalDataList(
    items: [RemixDataListItem(label: 'Status', value: 'Active')],
  ),
  'tooltip': () => const FortalTooltip(
    tooltipChild: FortalText('Tip'),
    child: FortalText('Target'),
  ),
  'accordion': () => SizedBox(
    width: 240,
    child: RemixAccordionGroup<String>(
      controller: RemixAccordionController<String>(),
      child: const FortalAccordion<String>(
        value: 'panel',
        title: 'Section',
        child: FortalText('Body'),
      ),
    ),
  ),
  'disclosure': () => const SizedBox(
    width: 240,
    child: FortalDisclosure(
      trigger: FortalText('Details'),
      content: FortalText('Body'),
    ),
  ),
  'toggle': () =>
      FortalToggle(selected: false, label: 'Bold', onChanged: _noop),
  'toggle_group': () => FortalToggleGroup<String>(
    selectedValue: 'a',
    onChanged: _noop,
    items: const [
      RemixToggleGroupItem(value: 'a', label: 'Left'),
      RemixToggleGroupItem(value: 'b', label: 'Right'),
    ],
  ),
  'text': () => const FortalText('Body copy'),
  'heading': () => const FortalHeading('Heading'),
  'code': () => const FortalCode('code'),
  'kbd': () => const FortalKbd('K'),
  'link': () => FortalLink('Link', onPressed: () {}),
  'app_bar': () =>
      const SizedBox(width: 320, child: FortalAppBar(title: 'Workspace')),
  'toast': () => const FortalToast(title: 'Saved'),
  'chart': () => SizedBox(
    width: 320,
    height: 180,
    child: FortalLineChart(
      series: [
        LineSeries(
          id: 'revenue',
          label: 'Revenue',
          points: [
            ChartPoint(id: 'monday', x: 0, y: 18),
            ChartPoint(id: 'tuesday', x: 1, y: 31),
          ],
        ),
      ],
    ),
  ),
  'sidebar': () => SizedBox(
    height: 240,
    child: FortalSidebar<String>(
      selectedValue: 'overview',
      onSelected: _noop,
      sections: const [
        RemixSidebarSection(
          label: 'Workspace',
          destinations: [
            RemixSidebarDestination(
              value: 'overview',
              label: 'Overview',
              icon: RemixIcons.home,
            ),
            RemixSidebarDestination(
              value: 'reports',
              label: 'Reports',
              icon: RemixIcons.search,
            ),
          ],
        ),
      ],
    ),
  ),
  'sidebar_layout': () => SizedBox(
    width: 440,
    height: 240,
    child: FortalSidebarLayout(
      sidebar: FortalSidebar<String>(
        selectedValue: 'overview',
        onSelected: _noop,
        sections: const [
          RemixSidebarSection(
            destinations: [
              RemixSidebarDestination(
                value: 'overview',
                label: 'Overview',
                icon: RemixIcons.home,
              ),
            ],
          ),
        ],
      ),
      body: const Center(child: FortalText('Content')),
    ),
  ),
  'calendar': () => FortalCalendar(
    value: _day,
    firstDate: _first,
    lastDate: _last,
    onChanged: _noop,
  ),
  'range_calendar': () => FortalRangeCalendar(
    value: _range,
    firstDate: _first,
    lastDate: _last,
    onChanged: _noop,
  ),
  'date_picker': () => FortalDatePicker(
    value: null,
    firstDate: _first,
    lastDate: _last,
    onChanged: _noop,
  ),
  'date_range_picker': () => FortalDateRangePicker(
    value: null,
    firstDate: _first,
    lastDate: _last,
    onChanged: _noop,
  ),
  'action_button': () =>
      FortalActionButton(label: 'Save changes', onAction: () async {}),
  'copy_button': () => const FortalCopyButton(value: 'npm i remix'),
  'split_button': () => FortalSplitButton<String>(
    label: 'Deploy',
    onPressed: () {},
    items: const [RemixMenuItem(value: 'preview', label: 'Deploy preview')],
  ),
  'pagination': () =>
      FortalPagination(page: 2, pageCount: 12, onPageChanged: _noop),
  'password_field': () => const SizedBox(
    width: 280,
    child: FortalPasswordField(
      label: 'Password',
      hintText: 'Enter a password',
      helperText: 'At least 12 characters.',
    ),
  ),
  'button_group': () => FortalButtonGroup<String>(
    items: [
      FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
      FortalButtonGroupItem(label: 'Rebase', onPressed: () {}),
    ],
    menuItems: const [RemixMenuItem(value: 'squash', label: 'Squash')],
  ),
  'tree_view': () => SizedBox(
    width: 280,
    child: FortalTreeView<String>(
      semanticLabel: 'Files',
      nodes: const [
        RemixTreeNode(
          value: 'src',
          label: 'src',
          children: [RemixTreeNode(value: 'app', label: 'app.dart')],
        ),
      ],
      expanded: const {'src'},
      selected: 'app',
      onExpandedChanged: _noop,
      onSelected: _noop,
    ),
  ),
  'bottom_sheet': () => SizedBox(
    width: 320,
    child: FortalBottomSheet(
      modal: false,
      title: 'Trip details',
      description: 'Lisbon to Porto, Friday',
      onClose: () {},
      closeLabel: 'Close',
      child: const FortalText('Departs 09:10.'),
    ),
  ),
  'resizable_panels': () => const SizedBox(
    width: 280,
    height: 120,
    child: FortalResizablePanels(
      semanticLabel: 'Panels',
      initialSizes: [1, 2],
      panels: [
        RemixResizablePanel(
          semanticLabel: 'Folders',
          minSize: 60,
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
  'color_picker': () => FortalColorPicker(
    semanticLabel: 'Accent color',
    value: const HSVColor.fromAHSV(1, 210, .6, .8),
    onChanged: _noop,
  ),
  'stepper': () => const SizedBox(
    width: 520,
    child: FortalStepper(
      current: 1,
      steps: [
        FortalStep(label: 'Account', description: 'Your details'),
        FortalStep(label: 'Workspace', description: 'Name and region'),
        FortalStep(label: 'Invite', description: 'Add teammates'),
      ],
    ),
  ),
  'empty_state': () => const SizedBox(
    width: 360,
    child: FortalEmptyState(
      title: 'No projects yet',
      body: 'Create a project to start tracking work.',
    ),
  ),
  'hover_card': () => FortalHoverCard(
    content: const FortalHoverCardProfile(
      name: 'Ana Souza',
      role: 'Product designer',
    ),
    child: FortalButton.outline(label: 'Hover for card', onPressed: () {}),
  ),
  'drawer': () => SizedBox(
    width: 320,
    height: 320,
    child: FortalDrawer(
      title: 'Filters',
      description: 'Narrow the list of invoices.',
      onClose: () {},
      closeLabel: 'Close drawer',
      child: const FortalText('Status and owner.'),
    ),
  ),
  'time_picker': () => SizedBox(
    width: 240,
    child: FortalTimePicker(
      label: 'Start time',
      description: 'Every 15 minutes.',
      value: const FortalTime(9, 0),
      onChanged: _noop,
    ),
  ),
  'scroll_area': () {
    final controller = ScrollController();
    return SizedBox(
      width: 220,
      height: 140,
      child: FortalScrollArea(
        controller: controller,
        scrollbars: .always,
        child: ListView(
          controller: controller,
          children: [for (var i = 1; i <= 12; i++) FortalText('Invoice $i')],
        ),
      ),
    );
  },
  'file_dropzone': () => SizedBox(
    width: 420,
    child: FortalFileDropzone(
      onPressed: () {},
      note: 'Up to 5 files',
      onRemove: _noop,
      files: const [
        FortalDropzoneFile(
          id: 'a',
          name: 'brief.pdf',
          size: '2.4 MB',
          status: .uploaded,
        ),
      ],
    ),
  ),
};

const _scale = 4.0;
const _boundaryKey = ValueKey('high-contrast-sweep');

class _Finding {
  const _Finding(this.label, this.ratio, this.floor, this.detail);

  final String label;
  final double ratio;
  final double floor;
  final String detail;

  @override
  String toString() =>
      '$label: ${ratio.toStringAsFixed(2)}:1 < $floor ($detail)';
}

Future<List<_Finding>> _measure(
  WidgetTester tester,
  Widget cell, {
  required bool dark,
}) async {
  await tester.binding.setSurfaceSize(const Size(640, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    FortalTheme(
      mode: dark ? .dark : .light,
      highContrast: true,
      child: WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Builder(
          builder: (context) => Align(
            alignment: .topLeft,
            child: RepaintBoundary(
              key: _boundaryKey,
              child: ColoredBox(
                color: FortalTokens.colorBackground.resolve(context),
                child: Padding(padding: const .all(24), child: cell),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull);

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  late _Pixels pixels;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _scale);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    pixels = _Pixels(data!.buffer.asUint8List(), image.width, image.height);
    image.dispose();
  });

  final findings = <_Finding>[];
  final bounds = Offset.zero & boundary.size;

  Rect? placed(RenderBox box) {
    if (!box.hasSize || box.size.isEmpty) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(boundary),
      Offset.zero & box.size,
    );
    return bounds.contains(rect.topLeft) && bounds.contains(rect.bottomRight)
        ? rect
        : null;
  }

  void visit(RenderObject object) {
    if (object is RenderOpacity && object.opacity == 0) return;
    if (object is RenderAnimatedOpacity && object.opacity.value == 0) return;
    if (object is RenderOffstage && object.offstage) return;

    if (object is RenderParagraph) {
      final text = object.text.toPlainText();
      final rect = placed(object);
      if (rect != null && text.trim().isNotEmpty) {
        final icon = text.runes.every((rune) => rune >= 0xE000);
        final ground = pixels.mostCommon(_ring(rect))!;
        final ink = pixels.mostCommon([rect], except: ground) ?? ground;
        findings.add(
          _Finding(
            icon ? 'icon' : 'text "$text"',
            contrastRatio(ink, ground),
            icon ? 3 : 4.5,
            '${_hex(ink)} with ${_hex(ground)}',
          ),
        );
      }
    } else if (object is RenderDecoratedBox) {
      final rect = placed(object);
      if (rect != null) {
        _decoration(pixels, rect, object.decoration, findings);
      }
    }
    object.visitChildren(visit);
  }

  visit(boundary);
  return findings;
}

void _decoration(
  _Pixels pixels,
  Rect rect,
  Decoration decoration,
  List<_Finding> findings,
) {
  final sides = <(String, BorderSide)>[];
  Color? fill;
  if (decoration is BoxDecoration) {
    fill = decoration.color;
    switch (decoration.border) {
      case final Border border:
        sides.addAll([
          ('top', border.top),
          ('right', border.right),
          ('bottom', border.bottom),
          ('left', border.left),
        ]);
      case final BorderDirectional border:
        sides.addAll([
          ('top', border.top),
          ('right', border.end),
          ('bottom', border.bottom),
          ('left', border.start),
        ]);
      default:
    }
  } else if (decoration is ShapeDecoration) {
    fill = decoration.color;
    if (decoration.shape case final OutlinedBorder shape) {
      sides.addAll([
        for (final name in ['top', 'right', 'bottom', 'left'])
          (name, shape.side),
      ]);
    }
  }

  var edged = false;
  for (final (name, side) in sides) {
    if (side.style == BorderStyle.none ||
        side.width <= 0 ||
        side.color.a == 0) {
      continue;
    }
    edged = true;
    final half = side.width / 2;
    final reach = side.width + 1.5;
    final (line, inside, outside) = switch (name) {
      'top' => (
        Offset(rect.center.dx, rect.top + half),
        Offset(rect.center.dx, rect.top + reach),
        Offset(rect.center.dx, rect.top - 1.5),
      ),
      'bottom' => (
        Offset(rect.center.dx, rect.bottom - half),
        Offset(rect.center.dx, rect.bottom - reach),
        Offset(rect.center.dx, rect.bottom + 1.5),
      ),
      'left' => (
        Offset(rect.left + half, rect.center.dy),
        Offset(rect.left + reach, rect.center.dy),
        Offset(rect.left - 1.5, rect.center.dy),
      ),
      _ => (
        Offset(rect.right - half, rect.center.dy),
        Offset(rect.right - reach, rect.center.dy),
        Offset(rect.right + 1.5, rect.center.dy),
      ),
    };
    final edge = pixels.at(line);
    final inner = pixels.at(inside);
    final outer = pixels.at(outside);
    // An edge in the colour of the ground outside it is a gap, not a frame.
    if (edge == outer) continue;
    final ratio = [
      contrastRatio(edge, inner),
      contrastRatio(edge, outer),
      contrastRatio(inner, outer),
    ].reduce((a, b) => a > b ? a : b);
    findings.add(
      _Finding(
        'edge $name ${_size(rect)}',
        ratio,
        3,
        '${_hex(edge)} between ${_hex(outer)} and ${_hex(inner)}',
      ),
    );
  }

  // A borderless fill no thicker than 12px is a rule or a bar; larger fills
  // are surfaces, which need no floor of their own.
  if (edged || fill == null || fill.a == 0 || rect.shortestSide > 12) return;
  final mark = pixels.at(rect.center);
  final beside = rect.width >= rect.height
      ? [
          Offset(rect.center.dx, rect.top - 0.5),
          Offset(rect.center.dx, rect.bottom + 0.5),
        ]
      : [
          Offset(rect.left - 0.5, rect.center.dy),
          Offset(rect.right + 0.5, rect.center.dy),
        ];
  final ratio = beside
      .map((point) => contrastRatio(mark, pixels.at(point)))
      .reduce((a, b) => a > b ? a : b);
  findings.add(
    _Finding(
      'mark ${_size(rect)}',
      ratio,
      3,
      '${_hex(mark)} beside ${beside.map((p) => _hex(pixels.at(p))).join(' and ')}',
    ),
  );
}

String _size(Rect rect) =>
    '${rect.width.toStringAsFixed(0)}x${rect.height.toStringAsFixed(0)}';

/// Raw RGBA pixels of the captured cell at [_scale].
class _Pixels {
  _Pixels(this._bytes, this._width, this._height);

  final Uint8List _bytes;
  final int _width;
  final int _height;

  Color _at(int x, int y) {
    final i = (y.clamp(0, _height - 1) * _width + x.clamp(0, _width - 1)) * 4;
    return Color.fromARGB(255, _bytes[i], _bytes[i + 1], _bytes[i + 2]);
  }

  Color at(Offset point) =>
      _at((point.dx * _scale).floor(), (point.dy * _scale).floor());

  /// The colour covering the most pixels of [rects], leaving out [except].
  /// Antialiased blends each cover less than the ink or the ground.
  Color? mostCommon(List<Rect> rects, {Color? except}) {
    final counts = <int, int>{};
    for (final rect in rects) {
      for (var y = (rect.top * _scale).ceil(); y < rect.bottom * _scale; y++) {
        for (
          var x = (rect.left * _scale).ceil();
          x < rect.right * _scale;
          x++
        ) {
          final color = _at(x, y).toARGB32();
          counts[color] = (counts[color] ?? 0) + 1;
        }
      }
    }
    counts.remove(except?.toARGB32());
    if (counts.isEmpty) return null;
    return Color(
      counts.keys.reduce((a, b) => counts[a]! >= counts[b]! ? a : b),
    );
  }
}

/// The 1px band around [rect].
List<Rect> _ring(Rect rect) {
  final outer = rect.inflate(1);
  return [
    Rect.fromLTRB(outer.left, outer.top, outer.right, rect.top),
    Rect.fromLTRB(outer.left, rect.bottom, outer.right, outer.bottom),
    Rect.fromLTRB(outer.left, rect.top, rect.left, rect.bottom),
    Rect.fromLTRB(rect.right, rect.top, outer.right, rect.bottom),
  ];
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

import 'package:flutter/widgets.dart';
import 'package:mix_chart/mix_chart.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Chart Component', type: LineChart)
Widget buildChartUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: _ChartStory(
      showMarkers: context.knobs.boolean(label: 'showMarkers (line)'),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

enum _Kind { line, bar, pie }

enum _Week { current, previous }

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Daily sign-ups per platform, for each week the story can show.
const _signups = {
  _Week.current: {
    'Web': [42.0, 51.0, 48.0, 63.0, 70.0, 38.0, 31.0],
    'iOS': [28.0, 33.0, 41.0, 39.0, 45.0, 52.0, 47.0],
    'Android': [19.0, 22.0, 27.0, 25.0, 31.0, 36.0, 34.0],
  },
  _Week.previous: {
    'Web': [36.0, 40.0, 45.0, 49.0, 52.0, 30.0, 27.0],
    'iOS': [24.0, 29.0, 30.0, 35.0, 37.0, 44.0, 40.0],
    'Android': [21.0, 20.0, 24.0, 23.0, 26.0, 30.0, 29.0],
  },
};

const _transition = ChartDataTransition(
  duration: Duration(milliseconds: 320),
  curve: Curves.easeInOut,
);

class _ChartStory extends StatefulWidget {
  const _ChartStory({required this.showMarkers, required this.highContrast});

  final bool showMarkers;
  final bool highContrast;

  @override
  State<_ChartStory> createState() => _ChartStoryState();
}

class _ChartStoryState extends State<_ChartStory> {
  var _kind = _Kind.line;
  var _week = _Week.current;
  var _selectedPoints = const <LinePointKey>{};
  var _selectedBars = const <BarSelectionKey>{};
  var _selectedSlices = const <Object>{};
  var _readout = 'Tap a point, bar or slice';

  Map<String, List<double>> get _data => _signups[_week]!;

  void _clearSelection() {
    _selectedPoints = const {};
    _selectedBars = const {};
    _selectedSlices = const {};
    _readout = 'Tap a point, bar or slice';
  }

  Widget _chart() => switch (_kind) {
    .line => FortalLineChart(
      semanticsLabel: 'Daily sign-ups by platform',
      highContrast: widget.highContrast,
      showMarkers: widget.showMarkers,
      dataTransition: _transition,
      series: [
        for (final MapEntry(key: platform, value: counts) in _data.entries)
          LineSeries(
            id: platform,
            label: platform,
            points: [
              for (final (day, count) in counts.indexed)
                ChartPoint(id: _days[day], x: day.toDouble(), y: count),
            ],
          ),
      ],
      xAxis: ChartAxis.numeric(
        interval: 1,
        labelFormatter: (value) => _days[value.round().clamp(0, 6)],
      ),
      selectedPoints: _selectedPoints,
      onPointTap: (hit) => setState(() {
        _selectedPoints = {hit.selectionKey};
        _readout = '${hit.seriesId}, ${hit.pointId}: ${hit.y.round()}';
      }),
    ),
    .bar => FortalBarChart(
      semanticsLabel: 'Daily sign-ups by platform',
      highContrast: widget.highContrast,
      dataTransition: _transition,
      groups: [
        for (final (day, label) in _days.indexed)
          BarGroup(
            id: label,
            label: label,
            bars: [
              for (final MapEntry(key: platform, value: counts)
                  in _data.entries)
                BarValue(id: platform, label: platform, toY: counts[day]),
            ],
          ),
      ],
      selectedItems: _selectedBars,
      onBarTap: (hit) => setState(() {
        _selectedBars = {hit.selectionKey};
        _readout = '${hit.barId}, ${hit.groupId}: ${hit.toY.round()}';
      }),
    ),
    .pie => FortalPieChart(
      semanticsLabel: 'Weekly sign-ups by platform',
      highContrast: widget.highContrast,
      centerRadius: 48,
      dataTransition: _transition,
      slices: [
        for (final MapEntry(key: platform, value: counts) in _data.entries)
          PieSlice(
            id: platform,
            label: platform,
            value: counts.fold(0.0, (sum, count) => sum + count),
          ),
      ],
      selectedSliceIds: _selectedSlices,
      onSliceTap: (hit) => setState(() {
        _selectedSlices = {hit.sliceId};
        _readout = '${hit.sliceId}: ${hit.value.round()} sign-ups';
      }),
    ),
  };

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 16,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: .center,
        children: [
          FortalSegmentedControl<_Kind>(
            semanticLabel: 'Chart type',
            items: const [
              RemixSegmentedControlItem(value: .line, label: 'Line'),
              RemixSegmentedControlItem(value: .bar, label: 'Bar'),
              RemixSegmentedControlItem(value: .pie, label: 'Pie'),
            ],
            selectedValue: _kind,
            onChanged: (kind) => setState(() {
              _kind = kind;
              _clearSelection();
            }),
          ),
          FortalSegmentedControl<_Week>(
            semanticLabel: 'Week',
            items: const [
              RemixSegmentedControlItem(value: .current, label: 'This week'),
              RemixSegmentedControlItem(value: .previous, label: 'Last week'),
            ],
            selectedValue: _week,
            onChanged: (week) => setState(() {
              _week = week;
              _clearSelection();
            }),
          ),
        ],
      ),
      SizedBox(height: 260, child: _chart()),
      FortalText(
        _readout,
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}

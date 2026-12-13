import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Segmented Control Component',
  type: RemixSegmentedControl,
)
Widget buildSegmentedControlUseCase(BuildContext context) =>
    const _SegmentedControlExample();

class _SegmentedControlExample extends StatefulWidget {
  const _SegmentedControlExample();

  @override
  State<_SegmentedControlExample> createState() =>
      _SegmentedControlExampleState();
}

class _SegmentedControlExampleState extends State<_SegmentedControlExample> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) => Center(
    child: FortalSegmentedControl<String>(
      items: const [
        RemixSegmentedControlItem(value: 'day', label: 'Day'),
        RemixSegmentedControlItem(value: 'week', label: 'Week'),
        RemixSegmentedControlItem(value: 'month', label: 'Month'),
        RemixSegmentedControlItem(value: 'year', label: 'Year'),
      ],
      selectedValue: _range,
      onChanged: (value) => setState(() => _range = value),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixSegmentedControl)
Widget buildSegmentedControlCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 260,
    columns: labelsOf(FortalSegmentedControlSize.values),
    rows: noRowAxis,
    cell: (row, column) => FortalSegmentedControl<String>(
      items: const [
        RemixSegmentedControlItem(value: 'day', label: 'Day'),
        RemixSegmentedControlItem(value: 'week', label: 'Week'),
      ],
      selectedValue: 'day',
      onChanged: (_) {},
      size: FortalSegmentedControlSize.values[column],
    ),
  );
}

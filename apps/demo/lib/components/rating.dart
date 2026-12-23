import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Rating Component', type: RemixRating)
Widget buildRatingUseCase(BuildContext context) {
  return _RatingExample(
    description: context.knobs.boolean(label: 'Description', initialValue: true)
        ? 'Your rating is shared with the author'
        : null,
    size: context.knobs.object.dropdown(
      label: 'size',
      options: FortalRatingSize.values,
      labelBuilder: (size) => size.name,
      initialOption: FortalRatingSize.size2,
    ),
    highContrast: context.knobs.boolean(label: 'High contrast'),
    enabled: context.knobs.boolean(label: 'Enabled', initialValue: true),
  );
}

class _RatingExample extends StatefulWidget {
  const _RatingExample({
    required this.description,
    required this.size,
    required this.highContrast,
    required this.enabled,
  });

  final String? description;
  final FortalRatingSize size;
  final bool highContrast;
  final bool enabled;

  @override
  State<_RatingExample> createState() => _RatingExampleState();
}

class _RatingExampleState extends State<_RatingExample> {
  int? _value = 4;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FortalRating(
        label: 'Rate this recipe',
        description: widget.description,
        value: _value,
        size: widget.size,
        highContrast: widget.highContrast,
        enabled: widget.enabled,
        onChanged: (value) => setState(() => _value = value),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixRating)
Widget buildRatingCatalogUseCase(BuildContext context) {
  const values = [null, 3];
  return CatalogMatrix(
    columns: labelsOf(FortalRatingSize.values),
    rows: const ['unrated', 'rated'],
    cellWidth: 240,
    cell: (row, column) => FortalRating(
      semanticLabel: 'Rating',
      valueLabelBuilder: null,
      size: FortalRatingSize.values[column],
      value: values[row],
      onChanged: (_) {},
    ),
  );
}

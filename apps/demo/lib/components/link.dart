import 'package:demo/helpers/catalog.dart';
import 'package:demo/helpers/story_navigator.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Shipping policy', type: FortalLink)
Widget buildLinkUseCase(BuildContext context) => storyNavigator(
  (context) => Center(
    child: FortalLink(
      'Read the shipping policy',
      onPressed: () => Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => Center(
            child: Column(
              mainAxisSize: .min,
              spacing: 12,
              children: [
                const FortalHeading('Shipping policy', headingLevel: 1),
                const FortalText('Orders ship within two business days.'),
                FortalButton.ghost(
                  label: 'Back',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

@widgetbook.UseCase(name: 'Catalog', type: FortalLink)
Widget buildLinkCatalogUseCase(BuildContext context) {
  final rowValues = [
    for (final underline in FortalLinkUnderline.values)
      for (final weight in FortalTextWeight.values)
        (underline: underline, weight: weight),
  ];
  return CatalogMatrix(
    columns: labelsOf(FortalTextSize.values),
    rows: [
      for (final value in rowValues)
        '${value.underline.name} / ${value.weight.name}',
    ],
    cell: (row, column) => FortalLink(
      'Link',
      onPressed: () {},
      size: FortalTextSize.values[column],
      underline: rowValues[row].underline,
      weight: rowValues[row].weight,
    ),
  );
}

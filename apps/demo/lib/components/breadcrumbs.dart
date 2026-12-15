import 'package:demo/helpers/catalog.dart';
import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Breadcrumbs Component', type: FortalBreadcrumbs)
Widget buildBreadcrumbsUseCase(BuildContext context) {
  final links = context.knobs.boolean(label: 'links', initialValue: true);
  return Center(
    child: SizedBox(
      width: context.knobs.double.slider(
        label: 'width',
        initialValue: 420,
        min: 160,
        max: 640,
      ),
      child: _BreadcrumbsExample(
        links: links,
        size: context.knobs.object.dropdown(
          label: 'size',
          options: FortalBreadcrumbsSize.values,
          labelBuilder: (size) => size.name,
          initialOption: FortalBreadcrumbsSize.size2,
        ),
      ),
    ),
  );
}

class _BreadcrumbsExample extends StatefulWidget {
  const _BreadcrumbsExample({required this.links, required this.size});

  final bool links;
  final FortalBreadcrumbsSize size;

  @override
  State<_BreadcrumbsExample> createState() => _BreadcrumbsExampleState();
}

class _BreadcrumbsExampleState extends State<_BreadcrumbsExample> {
  static const _pages = [
    'Studio',
    'Collection',
    'Mar Aberto, a print in four colors',
  ];
  var _page = 2;

  void _open(int page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    spacing: 12,
    children: [
      FortalBreadcrumbs(
        size: widget.size,
        semanticLabel: 'Breadcrumbs',
        items: [
          for (var index = 0; index <= _page; index++)
            FortalBreadcrumbItem(
              _pages[index],
              onPressed: widget.links && index < _page
                  ? () => _open(index)
                  : null,
            ),
        ],
      ),
      FortalText(switch (_page) {
        0 => 'Independent print studio',
        1 => 'Prints from the coastal series',
        _ => 'Screen print on cotton paper',
      }),
      if (_page < _pages.length - 1)
        FortalButton.soft(
          label: _page == 0 ? 'Browse collection' : 'View print',
          onPressed: () => _open(_page + 1),
        ),
    ],
  );
}

@widgetbook.UseCase(name: 'Catalog', type: FortalBreadcrumbs)
Widget buildBreadcrumbsCatalogUseCase(BuildContext context) => CatalogMatrix(
  cellWidth: 300,
  columns: labelsOf(FortalBreadcrumbsSize.values),
  rows: const ['links', 'text', 'truncated'],
  cell: (row, column) => SizedBox(
    width: row == 2 ? 200 : 290,
    child: FortalBreadcrumbs(
      size: FortalBreadcrumbsSize.values[column],
      items: [
        FortalBreadcrumbItem('Studio', onPressed: row == 1 ? null : () {}),
        const FortalBreadcrumbItem('Collection'),
        FortalBreadcrumbItem(row == 2 ? 'Mar Aberto, a print' : 'Mar Aberto'),
      ],
    ),
  ),
);

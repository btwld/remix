import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _key = GlobalKey();

@widgetbook.UseCase(name: 'Accordion Component', type: RemixAccordion)
Widget buildAvatarUseCase(BuildContext context) {
  return KeyedSubtree(
    key: _key,
    child: Scaffold(
      body: Center(
        child: SizedBox(
          width: 400,
          child: RemixAccordionGroup(
            controller: RemixAccordionController<String>(min: 0, max: 1),
            child: const Column(
              spacing: 8,
              children: [
                FortalAccordion(
                  value: 'accordion1',
                  title: 'Is it accessible?',
                  child: Text('Yes, it is accessible.'),
                ),
                FortalAccordion(
                  value: 'accordion2',
                  title: 'What payment methods are accepted?',
                  child: Text(
                    'Major credit and debit cards like Visa, MasterCard, and American Express, as well as digital payment options like PayPal and Apple Pay.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixAccordion)
Widget buildAccordionCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 280,
    columns: labelsOf(FortalAccordionSize.values),
    rows: labelsOf(FortalAccordionVariant.values),
    cell: (row, column) => _AccordionCatalogCell(
      size: FortalAccordionSize.values[column],
      variant: FortalAccordionVariant.values[row],
    ),
  );
}

/// An accordion reads its open state from the group above it, so each cell
/// owns its controller: a shared one would expand every cell together.
class _AccordionCatalogCell extends StatefulWidget {
  const _AccordionCatalogCell({required this.size, required this.variant});

  final FortalAccordionSize size;
  final FortalAccordionVariant variant;

  @override
  State<_AccordionCatalogCell> createState() => _AccordionCatalogCellState();
}

class _AccordionCatalogCellState extends State<_AccordionCatalogCell> {
  final _controller = RemixAccordionController<String>(min: 0, max: 1);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    child: RemixAccordionGroup(
      controller: _controller,
      child: FortalAccordion<String>(
        value: 'panel',
        title: 'Section',
        size: widget.size,
        variant: widget.variant,
        child: const FortalText('Panel body'),
      ),
    ),
  );
}

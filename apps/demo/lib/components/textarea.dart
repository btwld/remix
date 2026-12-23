import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Delivery notes', type: FortalTextArea)
Widget buildDeliveryNotesUseCase(BuildContext context) =>
    const _DeliveryNotes();

class _DeliveryNotes extends StatefulWidget {
  const _DeliveryNotes();

  @override
  State<_DeliveryNotes> createState() => _DeliveryNotesState();
}

class _DeliveryNotesState extends State<_DeliveryNotes> {
  var _draft = '';
  var _saved = '';

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          spacing: 12,
          children: [
            FortalTextArea(
              label: 'Delivery notes',
              hintText: 'e.g. Leave the parcel at reception.',
              minLines: 3,
              maxLines: 5,
              onChanged: (value) => setState(() => _draft = value.trim()),
            ),
            FortalButton(
              label: 'Save notes',
              onPressed: _draft == _saved
                  ? null
                  : () => setState(() => _saved = _draft),
            ),
            FortalText(_saved.isEmpty ? 'No notes saved' : 'Saved: $_saved'),
          ],
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: FortalTextArea)
Widget buildTextAreaCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 240,
    columns: labelsOf(FortalTextAreaSize.values),
    rows: labelsOf(FortalTextFieldVariant.values),
    cell: (row, column) => SizedBox(
      width: 200,
      child: FortalTextArea(
        semanticLabel: 'Text area',
        hintText: 'Text area',
        size: FortalTextAreaSize.values[column],
        variant: FortalTextFieldVariant.values[row],
      ),
    ),
  );
}

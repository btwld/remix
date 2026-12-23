import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'TextField Component', type: RemixTextField)
Widget buildTextFieldUseCase(BuildContext context) => const _TextFieldExample();

class _TextFieldExample extends StatefulWidget {
  const _TextFieldExample();

  @override
  State<_TextFieldExample> createState() => _TextFieldExampleState();
}

class _TextFieldExampleState extends State<_TextFieldExample> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.knobs.boolean(label: 'Enabled', initialValue: true);
    final showTrailing = context.knobs.boolean(
      label: 'Show Trailing',
      initialValue: true,
    );
    final maxLines = context.knobs.int.input(
      label: 'Max Lines',
      initialValue: 1,
    );
    return Center(
      child: SizedBox(
        width: 300,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => FortalTextField(
            controller: _controller,
            label: 'Order reference',
            trailing: showTrailing && _controller.text.isNotEmpty
                ? FortalIconButton.ghost(
                    icon: Icons.close_rounded,
                    semanticLabel: 'Clear',
                    onPressed: enabled ? _controller.clear : null,
                  )
                : null,
            leading: context.knobs.boolean(label: 'Show Leading')
                ? const Icon(Icons.search)
                : null,
            maxLines: maxLines < 1 ? 1 : maxLines,
            hintText: context.knobs.string(
              label: 'Hint Text',
              initialValue: 'e.g. ORD-1042',
            ),
            helperText: context.knobs.string(
              label: 'Helper Text',
              initialValue: 'Use the reference from your confirmation email.',
            ),
            enabled: enabled,
            variant: context.knobs.object.dropdown(
              label: 'variant',
              options: FortalTextFieldVariant.values,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.dropdown(
              label: 'size',
              options: FortalTextFieldSize.values,
              labelBuilder: (size) => size.name,
              initialOption: FortalTextFieldSize.size2,
            ),
          ),
        ),
      ),
    );
  }
}

@widgetbook.UseCase(name: 'Catalog', type: RemixTextField)
Widget buildTextFieldCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 220,
    columns: labelsOf(FortalTextFieldSize.values),
    rows: labelsOf(FortalTextFieldVariant.values),
    cell: (row, column) => SizedBox(
      width: 180,
      child: FortalTextField(
        semanticLabel: 'Text field',
        hintText: 'Text',
        size: FortalTextFieldSize.values[column],
        variant: FortalTextFieldVariant.values[row],
      ),
    ),
  );
}

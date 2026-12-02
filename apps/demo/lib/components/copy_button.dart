import 'package:demo/helpers/catalog.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _apiKey = 'pk_live_4f9a2c71e8b0';

@widgetbook.UseCase(name: 'Copy Button Component', type: FortalCopyButton)
Widget buildCopyButtonUseCase(BuildContext context) => Center(
  child: _CopyButtonStory(
    variant: context.knobs.object.dropdown(
      label: 'variant',
      options: FortalCopyButtonVariant.values,
      labelBuilder: (variant) => variant.name,
    ),
    iconOnly: context.knobs.boolean(label: 'iconOnly'),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
  ),
);

@widgetbook.UseCase(name: 'Catalog', type: FortalCopyButton)
Widget buildCopyButtonCatalogUseCase(BuildContext context) => CatalogMatrix(
  columns: const ['label', 'icon only', 'disabled'],
  rows: labelsOf(FortalCopyButtonVariant.values),
  cell: (row, column) => FortalCopyButton(
    value: _apiKey,
    variant: FortalCopyButtonVariant.values[row],
    iconOnly: column == 1,
    enabled: column != 2,
  ),
);

class _CopyButtonStory extends StatefulWidget {
  const _CopyButtonStory({
    required this.variant,
    required this.iconOnly,
    required this.enabled,
  });

  final FortalCopyButtonVariant variant;
  final bool iconOnly;
  final bool enabled;

  @override
  State<_CopyButtonStory> createState() => _CopyButtonStoryState();
}

class _CopyButtonStoryState extends State<_CopyButtonStory> {
  var _copies = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      Row(
        mainAxisSize: .min,
        spacing: 12,
        children: [
          const FortalCode(_apiKey),
          FortalCopyButton(
            value: _apiKey,
            variant: widget.variant,
            iconOnly: widget.iconOnly,
            label: 'Copy key',
            enabled: widget.enabled,
            onCopied: () => setState(() => _copies += 1),
          ),
        ],
      ),
      FortalText(
        switch (_copies) {
          0 => 'Key not copied yet',
          1 => 'Copied once',
          _ => 'Copied $_copies times',
        },
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}

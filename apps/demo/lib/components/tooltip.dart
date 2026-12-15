import 'package:demo/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Tooltip Component', type: RemixTooltip)
Widget buildTooltipUseCase(BuildContext context) => const _TooltipExample();

class _TooltipExample extends StatefulWidget {
  const _TooltipExample();

  @override
  State<_TooltipExample> createState() => _TooltipExampleState();
}

class _TooltipExampleState extends State<_TooltipExample> {
  var _showTotal = false;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        FortalTooltip(
          tooltipChild: const Text('Total includes shipping and tax'),
          child: FortalButton(
            label: _showTotal ? 'Hide order total' : 'Show order total',
            onPressed: () => setState(() => _showTotal = !_showTotal),
          ),
        ),
        if (_showTotal) const FortalText(r'Order total: $42.00'),
      ],
    ),
  );
}

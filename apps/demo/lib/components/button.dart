import 'package:demo/helpers/catalog.dart';
import 'package:demo/addons/icon_data_knob.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _key = GlobalKey();

void _showToast(BuildContext context, String message) {
  showRemixToast(
    context,
    RemixToastData(
      title: message,
      duration: const Duration(milliseconds: 1200),
    ),
  );
}

@widgetbook.UseCase(name: 'Button Component', type: RemixButton)
Widget buildButtonUseCase(BuildContext context) {
  return KeyedSubtree(
    key: _key,
    child: Scaffold(
      body: RemixToastScope(
        style: fortalToastStyle(),
        child: Builder(
          builder: (context) => Center(
            child: FortalButton(
              onPressed: () => _showToast(context, 'RemixButton pressed'),
              onLongPress:
                  context.knobs.boolean(
                    label: 'Enable Long Press',
                    // A long-press handler makes every tap wait 100ms for
                    // the arena, as on any Flutter button.
                    initialValue: false,
                  )
                  ? () => _showToast(context, 'RemixButton long pressed')
                  : null,
              enabled: context.knobs.boolean(
                label: 'Enabled',
                initialValue: true,
              ),
              loading: context.knobs.boolean(
                label: 'Loading',
                initialValue: false,
              ),
              label: context.knobs.string(
                label: 'label',
                initialValue: 'Press Me',
              ),
              leadingIcon: context.knobs.iconData(
                label: 'Leading Icon',
                initialValue: null,
              ),
              trailingIcon: context.knobs.iconData(
                label: 'Trailing Icon',
                initialValue: null,
              ),
              variant: context.knobs.object.dropdown(
                label: 'variant',
                options: FortalButtonVariant.values,
                labelBuilder: (variant) => variant.name,
              ),
              size: context.knobs.object.dropdown(
                label: 'size',
                options: FortalButtonSize.values,
                labelBuilder: (size) => size.name,
                initialOption: FortalButtonSize.size2,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixButton)
Widget buildButtonCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    columns: labelsOf(FortalButtonSize.values),
    rows: labelsOf(FortalButtonVariant.values),
    cell: (row, column) => FortalButton(
      label: 'Button',
      onPressed: () {},
      size: FortalButtonSize.values[column],
      variant: FortalButtonVariant.values[row],
    ),
  );
}

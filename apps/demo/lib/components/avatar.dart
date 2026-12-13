import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _key = GlobalKey();

@widgetbook.UseCase(name: 'Avatar Component', type: RemixAvatar)
Widget buildAvatarUseCase(BuildContext context) {
  // Empty by default: the web build cannot load a photo from a host that
  // sends no CORS headers, and the story then logs an error on every load.
  final imageUrl = context.knobs.string(label: 'Image URL', initialValue: '');

  return KeyedSubtree(
    key: _key,
    child: Scaffold(
      body: Center(
        child: Row(
          mainAxisAlignment: .center,
          children: [
            FortalAvatar(
              label: 'LF',
              foregroundImage: imageUrl.isNotEmpty
                  ? NetworkImage(imageUrl)
                  : null,
              variant: context.knobs.object.dropdown(
                label: 'variant',
                options: FortalAvatarVariant.values,
                labelBuilder: (variant) => variant.name,
              ),
              size: context.knobs.object.dropdown(
                label: 'size',
                options: FortalAvatarSize.values,
                labelBuilder: (size) => size.name,
                initialOption: FortalAvatarSize.size3,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixAvatar)
Widget buildAvatarCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    columns: labelsOf(FortalAvatarSize.values),
    rows: labelsOf(FortalAvatarVariant.values),
    cell: (row, column) => FortalAvatar(
      label: 'RF',
      size: FortalAvatarSize.values[column],
      variant: FortalAvatarVariant.values[row],
    ),
  );
}

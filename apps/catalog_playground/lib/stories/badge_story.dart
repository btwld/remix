import 'package:remix_catalog/remix_catalog.dart';

import '../ui/ui.dart';

final badgeStory = CatalogStory(
  id: 'badge',
  name: 'Badge',
  build: (context, knobs) => VanillaBadge(
    label: knobs.text('label', 'New'),
    variant: knobs.choice('variant', VanillaBadgeVariant.values),
  ),
);

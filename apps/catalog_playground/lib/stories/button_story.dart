import 'package:remix_catalog/remix_catalog.dart';

import '../ui/ui.dart';

final buttonStory = CatalogStory(
  id: 'button',
  name: 'Button',
  build: (context, knobs) => VanillaButton(
    label: knobs.text('label', 'Save'),
    variant: knobs.choice('variant', VanillaButtonVariant.values),
    size: knobs.choice(
      'size',
      VanillaButtonSize.values,
      initial: VanillaButtonSize.medium,
    ),
    loading: knobs.toggle('loading'),
    enabled: knobs.toggle('enabled', initial: true),
    onPressed: () {},
  ),
);

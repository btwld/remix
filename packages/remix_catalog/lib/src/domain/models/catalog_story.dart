import 'package:flutter/widgets.dart';

import 'knobs.dart';

/// Builds a story's widget from the current knob values.
typedef CatalogStoryBuilder =
    Widget Function(BuildContext context, Knobs knobs);

/// One entry in the catalog tree, such as `Button` under `Components`.
@immutable
class CatalogStory {
  const CatalogStory({
    required this.id,
    required this.name,
    required this.build,
    this.group = 'Components',
  });

  /// Stable id, used in the URL (`/button`) and to let a hand-written story
  /// replace a generated one.
  final String id;

  /// Label shown in the tree.
  final String name;

  /// Tree section the story is listed under.
  final String group;

  /// Builds the widget plus the knobs that drive it.
  final CatalogStoryBuilder build;
}

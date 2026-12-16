import 'package:flutter/widgets.dart';

import '../../../../domain/models/catalog_story.dart';
import '../../../../domain/models/knobs.dart';

/// Builds [story] with the knob values in [values].
class StoryCanvas extends StatelessWidget {
  const StoryCanvas({super.key, required this.story, required this.values});

  final CatalogStory story;

  /// The story's knob values in URL form.
  final Map<String, String> values;

  @override
  Widget build(BuildContext context) =>
      story.build(context, KnobRecorder(values));
}

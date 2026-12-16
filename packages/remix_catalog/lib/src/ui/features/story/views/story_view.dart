import 'package:flutter/widgets.dart';

import '../../../../domain/models/catalog_story.dart';
import '../../../core/shell_style.dart';
import '../../../../domain/models/preview_settings.dart';
import 'knobs_panel.dart';
import 'preview_frame.dart';
import 'preview_panel.dart';
import 'story_canvas.dart';

/// One story's page: the preview card and the properties panel.
class StoryView extends StatelessWidget {
  const StoryView({
    super.key,
    required this.story,
    required this.knobs,
    required this.onKnobChanged,
    required this.preview,
    required this.onPreviewChanged,
  });

  /// The open story.
  final CatalogStory story;

  /// Knob values of the open story, in URL form.
  final Map<String, String> knobs;

  /// Called when a knob changes; the catalog navigates to the new values.
  final KnobChanged onKnobChanged;

  /// Preview settings from the URL.
  final PreviewSettings preview;

  /// Called with new preview settings; the catalog navigates to them.
  final ValueChanged<PreviewSettings> onPreviewChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .fromSTEB(0, 16, 16, 16),
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: _PreviewCard(
              child: PreviewFrame(
                settings: preview,
                child: StoryCanvas(story: story, values: knobs),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 320,
            padding: const .all(16),
            decoration: BoxDecoration(
              color: ShellColors.surface,
              borderRadius: .circular(16),
            ),
            child: KnobsPanel(
              story: story,
              values: knobs,
              onChanged: onKnobChanged,
              trailing: PreviewSection(
                settings: preview,
                onChanged: onPreviewChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The page for a URL whose id matches no story.
class StoryNotFound extends StatelessWidget {
  const StoryNotFound({super.key, required this.storyId});

  /// The id from the URL.
  final String storyId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .fromSTEB(0, 16, 16, 16),
      child: _PreviewCard(
        child: Center(
          child: Text(
            'No story with id "$storyId".',
            style: ShellText.body.copyWith(color: ShellColors.muted),
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        border: .all(color: ShellColors.cardBorder),
        borderRadius: .circular(16),
      ),
      child: child,
    );
  }
}

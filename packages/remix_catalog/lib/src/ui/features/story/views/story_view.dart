import 'package:flutter/widgets.dart';

import '../../../../domain/models/catalog_story.dart';
import '../../../core/shell_controls.dart';
import '../../../core/shell_style.dart';
import '../../../../domain/models/preview_settings.dart';
import 'inspector_panel.dart';
import 'knobs_panel.dart';
import 'preview_frame.dart';
import 'preview_panel.dart';
import 'story_canvas.dart';

/// One story's page: the preview card, and beside it the trailing panel
/// with its Preview, Inspector and Motion tabs.
class StoryView extends StatefulWidget {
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

  /// Preview settings from the URL, the open tab among them.
  final PreviewSettings preview;

  /// Called with new preview settings; the catalog navigates to them.
  final ValueChanged<PreviewSettings> onPreviewChanged;

  @override
  State<StoryView> createState() => _StoryViewState();
}

class _StoryViewState extends State<StoryView> {
  /// Lets the inspector find the canvas, and keeps the canvas's state
  /// across knob changes.
  final _canvasKey = GlobalKey(debugLabel: 'StoryCanvas');

  static const _tabs = [
    ShellTab(
      value: CatalogPanel.preview,
      label: 'Preview',
      icon: ShellIcon.sliders,
    ),
    ShellTab(
      value: CatalogPanel.inspector,
      label: 'Inspector',
      icon: ShellIcon.braces,
    ),
    ShellTab(
      value: CatalogPanel.motion,
      label: 'Motion',
      icon: ShellIcon.easing,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final preview = widget.preview;

    return Padding(
      padding: const .fromSTEB(0, 16, 16, 16),
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: _PreviewCard(
              child: PreviewFrame(
                settings: preview,
                child: StoryCanvas(
                  key: _canvasKey,
                  story: widget.story,
                  values: widget.knobs,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 320,
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: 10,
              children: [
                ShellTabBar<CatalogPanel>(
                  tabs: _tabs,
                  selected: preview.panel,
                  semanticLabel: 'Panel',
                  onSelected: (panel) =>
                      widget.onPreviewChanged(preview.copyWith(panel: panel)),
                ),
                Expanded(
                  child: Container(
                    padding: const .all(16),
                    decoration: BoxDecoration(
                      color: ShellColors.surface,
                      borderRadius: .circular(16),
                    ),
                    child: switch (preview.panel) {
                      .preview => KnobsPanel(
                        story: widget.story,
                        values: widget.knobs,
                        onChanged: widget.onKnobChanged,
                        trailing: PreviewSection(
                          settings: preview,
                          onChanged: widget.onPreviewChanged,
                        ),
                      ),
                      .inspector => InspectorPanel(canvasKey: _canvasKey),
                      .motion => InspectorPanel(
                        key: const ValueKey('motion'),
                        canvasKey: _canvasKey,
                        motion: true,
                      ),
                    },
                  ),
                ),
              ],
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

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Resizable Panels Component',
  type: RemixResizablePanels,
)
Widget buildResizablePanelsUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: _ResizablePanelsStory(
      direction: context.knobs.object.dropdown(
        label: 'direction',
        options: Axis.values,
        labelBuilder: (axis) => axis.name,
      ),
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

const _panes = [
  ('Folders', ['Inbox', 'Drafts', 'Sent', 'Archive']),
  ('Messages', ['Invoice #1042', 'Standup notes', 'Offsite agenda']),
  ('Preview', ['Hi team, the offsite moves to Thursday.']),
];

class _ResizablePanelsStory extends StatefulWidget {
  const _ResizablePanelsStory({
    required this.direction,
    required this.enabled,
    required this.highContrast,
  });

  final Axis direction;
  final bool enabled;
  final bool highContrast;

  @override
  State<_ResizablePanelsStory> createState() => _ResizablePanelsStoryState();
}

class _ResizablePanelsStoryState extends State<_ResizablePanelsStory> {
  var _sizes = const [1.0, 1.5, 2.0];

  @override
  Widget build(BuildContext context) {
    final total = _sizes.fold(0.0, (sum, size) => sum + size);

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        SizedBox(
          height: 320,
          child: FortalResizablePanels(
            semanticLabel: 'Mail',
            direction: widget.direction,
            enabled: widget.enabled,
            highContrast: widget.highContrast,
            sizes: _sizes,
            onSizesChanged: (next) => setState(() => _sizes = next),
            panels: [
              for (final (index, (title, lines)) in _panes.indexed)
                RemixResizablePanel(
                  semanticLabel: title,
                  minSize: 80,
                  // The folder list may hide entirely, as mail sidebars do.
                  collapsible: index == 0,
                  child: _Pane(title: title, lines: lines),
                ),
            ],
          ),
        ),
        FortalText(
          [
            for (final (index, (title, _)) in _panes.indexed)
              '$title ${(_sizes[index] / total * 100).round()}%',
          ].join(' · '),
          size: .size1,
          style: TextStyler().color(FortalTokens.gray11()),
        ),
      ],
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  // A list rather than a column: a pane dragged short scrolls instead of
  // overflowing.
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      FortalText(title, size: .size2, weight: .medium, truncate: true),
      for (final line in lines)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FortalText(
            line,
            size: .size1,
            truncate: true,
            style: TextStyler().color(FortalTokens.gray11()),
          ),
        ),
    ],
  );
}

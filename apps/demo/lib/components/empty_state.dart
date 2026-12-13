import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Empty State Component', type: FortalEmptyState)
Widget buildEmptyStateUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: const _EmptyStateStory(),
  ),
);

enum _Folder {
  inbox(
    'Inbox',
    RemixIcons.chat,
    'You are all caught up',
    'New messages from your team show up here.',
  ),
  starred(
    'Starred',
    RemixIcons.star,
    'No starred messages',
    'Star a message to keep it one click away.',
  ),
  archive(
    'Archive',
    RemixIcons.box,
    'The archive is empty',
    'Archived conversations leave the inbox but stay searchable.',
  );

  const _Folder(this.label, this.icon, this.title, this.body);

  final String label;
  final IconData icon;
  final String title;
  final String body;
}

class _EmptyStateStory extends StatefulWidget {
  const _EmptyStateStory();

  @override
  State<_EmptyStateStory> createState() => _EmptyStateStoryState();
}

class _EmptyStateStoryState extends State<_EmptyStateStory> {
  var _folder = _Folder.starred;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 8,
    children: [
      FortalSegmentedControl<_Folder>(
        semanticLabel: 'Folder',
        items: [
          for (final folder in _Folder.values)
            RemixSegmentedControlItem(value: folder, label: folder.label),
        ],
        selectedValue: _folder,
        onChanged: (folder) => setState(() => _folder = folder),
      ),
      // Switching folders changes the icon and copy, which the state
      // crossfades in place.
      FortalEmptyState(
        icon: _folder.icon,
        title: _folder.title,
        body: _folder.body,
        action: _folder == .inbox
            ? null
            : FortalButton.outline(
                label: 'Go to inbox',
                onPressed: () => setState(() => _folder = .inbox),
              ),
      ),
    ],
  );
}

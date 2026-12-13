import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Context Menu Component', type: RemixContextMenu)
Widget buildContextMenuUseCase(BuildContext context) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: _ContextMenuStory(
      enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
      highContrast: context.knobs.boolean(label: 'highContrast'),
    ),
  ),
);

enum _Action { open, pin, duplicate, delete }

class _ContextMenuStory extends StatefulWidget {
  const _ContextMenuStory({required this.enabled, required this.highContrast});

  final bool enabled;
  final bool highContrast;

  @override
  State<_ContextMenuStory> createState() => _ContextMenuStoryState();
}

class _ContextMenuStoryState extends State<_ContextMenuStory> {
  var _pinned = false;
  var _copies = 0;
  var _deleted = false;
  var _status = 'Right-click the file, or long press on touch';

  void _run(_Action action) => setState(() {
    switch (action) {
      case .open:
        _status = 'Opened Q3 report.pdf';
      case .pin:
        _pinned = !_pinned;
        _status = _pinned ? 'Pinned to the top' : 'Unpinned';
      case .duplicate:
        _copies += 1;
        _status = 'Created Q3 report copy $_copies.pdf';
      case .delete:
        _deleted = true;
        _status = 'Moved to trash';
    }
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      FortalContextMenu<_Action>(
        enabled: widget.enabled && !_deleted,
        highContrast: widget.highContrast,
        onSelected: _run,
        items: [
          const RemixMenuItem(
            value: .open,
            label: 'Open',
            leadingIcon: Icons.open_in_new,
          ),
          RemixMenuItem(
            value: .pin,
            label: _pinned ? 'Unpin' : 'Pin to top',
            leadingIcon: Icons.push_pin_outlined,
          ),
          const RemixMenuItem(
            value: .duplicate,
            label: 'Duplicate',
            leadingIcon: Icons.copy_outlined,
            trailingText: '⌘D',
          ),
          const RemixMenuDivider(),
          RemixMenuItem(
            value: .delete,
            label: 'Delete',
            leadingIcon: Icons.delete_outline,
            style: fortalContextMenuItemStyle(destructive: true),
          ),
        ],
        child: FortalCard(
          child: Row(
            spacing: 12,
            children: [
              Icon(
                _deleted ? Icons.delete_outline : Icons.picture_as_pdf_outlined,
                size: 20,
                color: FortalTokens.gray11.resolve(context),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    FortalText('Q3 report.pdf', size: .size2, weight: .medium),
                    FortalText(
                      _pinned ? '2.4 MB · Pinned' : '2.4 MB',
                      size: .size1,
                      style: TextStyler().color(FortalTokens.gray11()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      FortalText(
        _status,
        size: .size1,
        align: .center,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}

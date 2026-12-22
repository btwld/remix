import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _key = GlobalKey();

@widgetbook.UseCase(name: 'Popover Component', type: RemixPopover)
Widget buildPopoverUseCase(BuildContext context) {
  final consumeOutsideTaps = context.knobs.boolean(
    label: 'Consume outside taps',
    initialValue: true,
  );

  return KeyedSubtree(
    key: _key,
    child: Scaffold(
      body: Center(
        child: _InvitePopover(consumeOutsideTaps: consumeOutsideTaps),
      ),
    ),
  );
}

/// The trigger is a real button, so it takes focus and shows hover, and the
/// popover returns focus to it on close.
class _InvitePopover extends StatefulWidget {
  const _InvitePopover({required this.consumeOutsideTaps});

  final bool consumeOutsideTaps;

  @override
  State<_InvitePopover> createState() => _InvitePopoverState();
}

class _InvitePopoverState extends State<_InvitePopover> {
  final _controller = MenuController();
  final _triggerFocus = FocusNode(debugLabel: 'Invite');

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  /// What the last request asked for. `MenuController.isOpen` stays true
  /// until the exit animation ends, so it cannot tell a click during the exit
  /// from a click on an open popover.
  var _openRequested = false;

  void _toggle() => _openRequested ? _controller.close() : _controller.open();

  @override
  Widget build(BuildContext context) => FortalPopover(
    controller: _controller,
    openOnTap: false,
    triggerFocusNode: _triggerFocus,
    consumeOutsideTaps: widget.consumeOutsideTaps,
    onOpenRequested: (position, showOverlay) {
      _openRequested = true;
      showOverlay();
    },
    onCloseRequested: (hideOverlay) {
      _openRequested = false;
      hideOverlay();
    },
    popoverChild: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          StyledText(
            'Invite teammates',
            style: TextStyler()
                .fontSize(16)
                .fontWeight(.w600)
                .color(FortalTokens.gray12()),
          ),
          StyledText(
            'Copy a sample invitation for this project.',
            style: TextStyler().fontSize(14).color(FortalTokens.gray11()),
          ),
          const FortalCopyButton(
            label: 'Copy invite link',
            value: 'https://example.com/invite/demo-project',
          ),
        ],
      ),
    ),
    child: FortalButton.outline(
      label: 'Invite',
      leadingIcon: Icons.group_add_outlined,
      focusNode: _triggerFocus,
      onPressed: _toggle,
    ),
  );
}

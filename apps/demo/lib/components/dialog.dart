import 'package:demo/helpers/catalog.dart';
import 'package:demo/helpers/story_navigator.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Dialog Component', type: RemixDialog)
Widget buildDialogUseCase(BuildContext context) => storyNavigator(
  (_) => const _ConfirmationExample(
    trigger: 'Open Dialog',
    title: 'Revoke access',
    description: 'The demo application will lose access to this workspace.',
    action: 'Revoke access',
    before: 'Application access is active',
    after: 'Application access revoked',
  ),
);

@widgetbook.UseCase(name: 'Alert Dialog', type: RemixDialog)
Widget buildAlertDialogUseCase(BuildContext context) => storyNavigator(
  (_) => const _ConfirmationExample(
    trigger: 'Delete project',
    title: 'Delete project?',
    description: 'This removes the demo project from the workspace.',
    action: 'Delete project',
    before: 'Demo project is active',
    after: 'Demo project deleted',
    alert: true,
  ),
);

class _ConfirmationExample extends StatefulWidget {
  const _ConfirmationExample({
    required this.trigger,
    required this.title,
    required this.description,
    required this.action,
    required this.before,
    required this.after,
    this.alert = false,
  });

  final String trigger;
  final String title;
  final String description;
  final String action;
  final String before;
  final String after;
  final bool alert;

  @override
  State<_ConfirmationExample> createState() => _ConfirmationExampleState();
}

class _ConfirmationExampleState extends State<_ConfirmationExample> {
  var _confirmed = false;

  Future<void> _open() async {
    Widget dialog(BuildContext context) => FortalDialog(
      title: widget.title,
      description: widget.description,
      actions: [
        FortalButton.ghost(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        FortalButton(
          label: widget.action,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    final confirmed = widget.alert
        ? await showFortalAlertDialog<bool>(
            context: context,
            useRootNavigator: false,
            semanticLabel: widget.title,
            builder: dialog,
          )
        : await showFortalDialog<bool>(
            context: context,
            useRootNavigator: false,
            barrierLabel: 'Dismiss',
            builder: dialog,
          );
    if (mounted && confirmed == true) setState(() => _confirmed = true);
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        FortalText(_confirmed ? widget.after : widget.before),
        FortalButton(
          label: widget.trigger,
          onPressed: _confirmed ? null : _open,
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixDialog)
Widget buildDialogCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 340,
    columns: labelsOf(FortalDialogSize.values),
    rows: const ['top', 'center', 'bottom'],
    // Built inline rather than through showRemixDialog: routed modal dialogs
    // cannot be shown side by side, and the surface metrics these size and alignment values
    // drive are visible without the route.
    cell: (row, column) => FortalDialog(
      size: FortalDialogSize.values[column],
      align: const [
        Alignment.topCenter,
        Alignment.center,
        Alignment.bottomCenter,
      ][row],
      title: 'Title',
      description: 'Description',
      child: const FortalText('Body'),
    ),
  );
}

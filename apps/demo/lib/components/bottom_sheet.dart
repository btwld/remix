import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The sheet's transition reads [FortalTheme], which the theme addon puts
/// inside the story rather than above the app's navigator. A navigator of the
/// story's own keeps the sheet's route under the theme.
@widgetbook.UseCase(name: 'Bottom Sheet Component', type: RemixBottomSheet)
Widget buildBottomSheetUseCase(BuildContext context) => Navigator(
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    // Knobs are read in the route so that changing one rebuilds the page.
    pageBuilder: (context, _, _) => Center(
      child: _BottomSheetStory(
        showHandle: context.knobs.boolean(
          label: 'showHandle',
          initialValue: true,
        ),
        barrierDismissible: context.knobs.boolean(
          label: 'barrierDismissible',
          initialValue: true,
        ),
        highContrast: context.knobs.boolean(label: 'highContrast'),
      ),
    ),
  ),
);

const _options = [
  ('standard', 'Standard', '3 to 5 business days, free'),
  ('express', 'Express', 'Tomorrow by 6 pm, \$9'),
  ('pickup', 'Store pickup', 'Today after 4 pm, free'),
];

class _BottomSheetStory extends StatefulWidget {
  const _BottomSheetStory({
    required this.showHandle,
    required this.barrierDismissible,
    required this.highContrast,
  });

  final bool showHandle;
  final bool barrierDismissible;
  final bool highContrast;

  @override
  State<_BottomSheetStory> createState() => _BottomSheetStoryState();
}

class _BottomSheetStoryState extends State<_BottomSheetStory> {
  var _choice = _options.first;

  Future<void> _open() async {
    final picked = await showFortalBottomSheet<String>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: widget.barrierDismissible,
      barrierLabel: 'Close delivery options',
      builder: (context) => FortalBottomSheet(
        title: 'Delivery',
        description: 'Choose when the order should arrive.',
        closeLabel: 'Close',
        showHandle: widget.showHandle,
        highContrast: widget.highContrast,
        onClose: () => Navigator.pop(context),
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: 8,
          children: [
            for (final (id, title, detail) in _options)
              FortalButton(
                label: '$title · $detail',
                variant: id == _choice.$1 ? .soft : .outline,
                onPressed: () => Navigator.pop(context, id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _choice = _options.firstWhere((o) => o.$1 == picked));
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FortalButton(label: 'Delivery options', onPressed: _open),
      FortalText(
        'Delivery: ${_choice.$2}',
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}

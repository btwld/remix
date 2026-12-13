import 'package:demo/helpers/story_navigator.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Drawer Component', type: FortalDrawer)
Widget buildDrawerUseCase(BuildContext context) => storyNavigator(
  (context) => Center(
    child: _DrawerStory(
      side: context.knobs.object.dropdown(
        label: 'side',
        options: FortalDrawerSide.values,
        labelBuilder: (side) => side.name,
      ),
      barrierDismissible: context.knobs.boolean(
        label: 'barrierDismissible',
        initialValue: true,
      ),
    ),
  ),
);

enum _Sort { newest, oldest, popular }

class _Filters {
  const _Filters({required this.sort, required this.inStockOnly});

  final _Sort sort;
  final bool inStockOnly;
}

class _DrawerStory extends StatefulWidget {
  const _DrawerStory({required this.side, required this.barrierDismissible});

  final FortalDrawerSide side;
  final bool barrierDismissible;

  @override
  State<_DrawerStory> createState() => _DrawerStoryState();
}

class _DrawerStoryState extends State<_DrawerStory> {
  var _filters = const _Filters(sort: .newest, inStockOnly: false);

  Future<void> _open() async {
    final applied = await showFortalDrawer<_Filters>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: widget.barrierDismissible,
      barrierLabel: 'Close filters',
      builder: (context) => FortalDrawer(
        title: 'Filters',
        description: 'Narrow the catalog. Changes apply when you press Apply.',
        closeLabel: 'Close',
        side: widget.side,
        onClose: () => Navigator.pop(context),
        child: _FilterForm(initial: _filters),
      ),
    );
    if (applied == null || !mounted) return;
    setState(() => _filters = applied);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FortalButton.outline(
        label: 'Filters',
        leadingIcon: RemixIcons.sliders,
        onPressed: _open,
      ),
      FortalText(
        'Sorted by ${_filters.sort.name}'
        '${_filters.inStockOnly ? ', in stock only' : ''}',
        size: .size1,
        style: TextStyler().color(FortalTokens.gray11()),
      ),
    ],
  );
}

/// The drawer's body keeps a draft, so closing without Apply discards it.
class _FilterForm extends StatefulWidget {
  const _FilterForm({required this.initial});

  final _Filters initial;

  @override
  State<_FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends State<_FilterForm> {
  late var _sort = widget.initial.sort;
  late var _inStockOnly = widget.initial.inStockOnly;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 16,
    children: [
      FortalSegmentedControl<_Sort>(
        semanticLabel: 'Sort by',
        items: const [
          RemixSegmentedControlItem(value: .newest, label: 'Newest'),
          RemixSegmentedControlItem(value: .oldest, label: 'Oldest'),
          RemixSegmentedControlItem(value: .popular, label: 'Popular'),
        ],
        selectedValue: _sort,
        onChanged: (sort) => setState(() => _sort = sort),
      ),
      FortalCheckbox(
        label: 'In stock only',
        selected: _inStockOnly,
        onChanged: (value) => setState(() => _inStockOnly = value ?? false),
      ),
      Row(
        mainAxisAlignment: .end,
        spacing: 8,
        children: [
          FortalButton.ghost(
            label: 'Reset',
            onPressed: () => setState(() {
              _sort = .newest;
              _inStockOnly = false;
            }),
          ),
          FortalButton(
            label: 'Apply',
            onPressed: () => Navigator.pop(
              context,
              _Filters(sort: _sort, inStockOnly: _inStockOnly),
            ),
          ),
        ],
      ),
    ],
  );
}

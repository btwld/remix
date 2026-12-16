import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../domain/models/catalog_story.dart';
import '../../../core/shell_controls.dart';
import '../../../core/shell_style.dart';

/// The catalog frame: the sidebar (search and story tree) beside the open
/// story. It lives in a go_router `ShellRoute`, so the sidebar keeps its
/// search text and scroll position while stories change.
class CatalogShell extends StatefulWidget {
  const CatalogShell({
    super.key,
    required this.stories,
    required this.selectedId,
    required this.onSelect,
    required this.child,
  });

  /// Every story, in tree order.
  final List<CatalogStory> stories;

  /// The id in the URL, if any.
  final String? selectedId;

  /// Opens a story, as it was left.
  final ValueChanged<String> onSelect;

  /// The open story's page.
  final Widget child;

  @override
  State<CatalogShell> createState() => _CatalogShellState();
}

class _CatalogShellState extends State<CatalogShell> {
  final _searchFocus = FocusNode(debugLabel: 'catalog search');
  String _search = '';

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _searchFocus.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _searchFocus.requestFocus,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: ShellColors.background,
          child: DefaultTextStyle(
            style: ShellText.body,
            child: Row(
              crossAxisAlignment: .stretch,
              children: [
                SizedBox(width: 248, child: _sidebar()),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sidebar() {
    final query = _search.trim().toLowerCase();
    final groups = <String, List<CatalogStory>>{};
    for (final story in widget.stories) {
      if (query.isNotEmpty && !story.name.toLowerCase().contains(query)) {
        continue;
      }
      groups.putIfAbsent(story.group, () => []).add(story);
    }

    return ListView(
      padding: const .all(16),
      children: [
        ShellTextInput(
          value: _search,
          focusNode: _searchFocus,
          pill: true,
          placeholder: 'Search components',
          semanticLabel: 'Search components',
          trailing: Text(
            defaultTargetPlatform == .macOS ? '⌘K' : 'Ctrl K',
            style: ShellText.body.copyWith(color: ShellColors.muted),
          ),
          onChanged: (value) => setState(() => _search = value),
        ),
        if (groups.isEmpty) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const .symmetric(horizontal: 12),
            child: Text(
              'No match for "${_search.trim()}".',
              style: ShellText.sectionHeader,
            ),
          ),
        ],
        for (final MapEntry(key: group, value: stories) in groups.entries) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const .symmetric(horizontal: 12),
            child: Text(group, style: ShellText.sectionHeader),
          ),
          const SizedBox(height: 8),
          for (final story in stories) ...[
            ShellNavItem(
              label: story.name,
              selected: story.id == widget.selectedId,
              onPressed: () => widget.onSelect(story.id),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ],
    );
  }
}

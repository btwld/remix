import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Responsive workspace', type: FortalSidebarLayout)
Widget buildSidebarLayoutUseCase(BuildContext context) =>
    const _SidebarLayoutExample();

enum _Page {
  overview('Overview', Icons.space_dashboard_outlined, 'Three orders to ship'),
  settings(
    'Settings',
    Icons.settings_outlined,
    'Shipping notifications are on',
  );

  const _Page(this.title, this.icon, this.summary);

  final String title;
  final IconData icon;
  final String summary;
}

class _SidebarLayoutExample extends StatefulWidget {
  const _SidebarLayoutExample();

  @override
  State<_SidebarLayoutExample> createState() => _SidebarLayoutExampleState();
}

class _SidebarLayoutExampleState extends State<_SidebarLayoutExample> {
  var _page = _Page.overview;

  @override
  Widget build(BuildContext context) => FortalSidebarLayout(
    sidebar: Builder(
      builder: (context) => FortalSidebar<_Page>(
        semanticLabel: 'Workspace navigation',
        sections: [
          RemixSidebarSection(
            label: 'Workspace',
            destinations: [
              for (final page in _Page.values)
                RemixSidebarDestination(
                  value: page,
                  label: page.title,
                  icon: page.icon,
                ),
            ],
          ),
        ],
        selectedValue: _page,
        onSelected: (page) {
          setState(() => _page = page);
          FortalSidebarLayoutScope.of(context).closeCompact();
        },
      ),
    ),
    header: Builder(
      builder: (context) {
        final layout = FortalSidebarLayoutScope.of(context);
        return FortalAppBar(
          title: _page.title,
          leading: layout.isCompact
              ? FortalIconButton.ghost(
                  icon: Icons.menu,
                  semanticLabel: 'Open navigation',
                  onPressed: layout.openCompact,
                )
              : null,
        );
      },
    ),
    body: Center(child: FortalText(_page.summary)),
  );
}

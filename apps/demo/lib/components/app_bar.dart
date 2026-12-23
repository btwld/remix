import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Builds the [RemixAppBar] page header demo for Widgetbook.
@widgetbook.UseCase(name: 'Page header', type: RemixAppBar)
Widget buildAppBarUseCase(BuildContext context) => const AppBarExample();

/// Example screen presenting a [RemixAppBar] with navigation and action controls.
class AppBarExample extends StatefulWidget {
  /// Creates an [AppBarExample].
  const AppBarExample({super.key});

  @override
  State<AppBarExample> createState() => _AppBarExampleState();
}

enum _Page {
  overview('Workspace'),
  orders('Orders'),
  search('Search orders'),
  newOrder('New order');

  const _Page(this.title);

  final String title;
}

class _AppBarExampleState extends State<AppBarExample> {
  final _orders = ['Mar Aberto print', 'Orla notebook'];
  var _page = _Page.orders;
  var _input = '';

  void _open(_Page page) => setState(() {
    _page = page;
    _input = '';
  });

  @override
  Widget build(BuildContext context) {
    final orders = _orders.where(
      (order) => order.toLowerCase().contains(_input.trim().toLowerCase()),
    );
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        FortalAppBar(
          leading: _page == .overview
              ? null
              : FortalIconButton.ghost(
                  icon: Icons.arrow_back,
                  semanticLabel: 'Back',
                  onPressed: () =>
                      _open(_page == .orders ? _Page.overview : _Page.orders),
                ),
          title: _page.title,
          actions: [
            if (_page == .orders) ...[
              FortalIconButton.ghost(
                icon: Icons.search,
                semanticLabel: 'Search orders',
                onPressed: () => _open(.search),
              ),
              FortalButton(
                label: 'New order',
                onPressed: () => _open(.newOrder),
              ),
            ],
          ],
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_page == .overview)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FortalButton(
                      label: 'View orders',
                      onPressed: () => _open(.orders),
                    ),
                  ),
                if (_page == .search || _page == .newOrder) ...[
                  FortalTextField(
                    key: ValueKey(_page),
                    label: _page == .search ? 'Order name' : 'Item name',
                    onChanged: (value) => setState(() => _input = value),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_page == .orders || _page == .search) ...[
                  for (final order in orders) FortalText(order),
                  if (orders.isEmpty) const FortalText('No matching orders'),
                ],
                if (_page == .newOrder)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FortalButton(
                      label: 'Create order',
                      onPressed: _input.trim().isEmpty
                          ? null
                          : () {
                              _orders.insert(0, _input.trim());
                              _open(.orders);
                            },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

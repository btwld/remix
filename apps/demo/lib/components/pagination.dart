import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _perPage = 20;

@widgetbook.UseCase(name: 'Pagination Component', type: FortalPagination)
Widget buildPaginationUseCase(BuildContext context) => Center(
  child: _PaginationStory(
    pageCount: context.knobs.int.slider(
      label: 'pageCount',
      initialValue: 12,
      min: 1,
      max: 40,
    ),
    enabled: context.knobs.boolean(label: 'enabled', initialValue: true),
  ),
);

class _PaginationStory extends StatefulWidget {
  const _PaginationStory({required this.pageCount, required this.enabled});

  final int pageCount;
  final bool enabled;

  @override
  State<_PaginationStory> createState() => _PaginationStoryState();
}

class _PaginationStoryState extends State<_PaginationStory> {
  var _page = 1;

  @override
  Widget build(BuildContext context) {
    final page = _page.clamp(1, widget.pageCount);
    final total = widget.pageCount * _perPage;
    final first = (page - 1) * _perPage + 1;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: .min,
        spacing: 12,
        children: [
          FortalPagination(
            page: page,
            pageCount: widget.pageCount,
            onPageChanged: widget.enabled
                ? (next) => setState(() => _page = next)
                : null,
          ),
          FortalText(
            'Orders $first to ${page * _perPage} of $total',
            size: .size1,
            style: TextStyler().color(FortalTokens.gray11()),
          ),
        ],
      ),
    );
  }
}

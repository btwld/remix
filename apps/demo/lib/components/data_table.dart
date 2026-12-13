import 'package:demo/helpers/catalog.dart';
import 'package:flutter/material.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

typedef _Member = ({String name, String role, int commits});

const _members = <_Member>[
  (name: 'Ada Lovelace', role: 'Analyst', commits: 128),
  (name: 'Grace Hopper', role: 'Compiler lead', commits: 342),
  (name: 'Alan Turing', role: 'Researcher', commits: 97),
  (name: 'Katherine Johnson', role: 'Navigator', commits: 215),
];

@widgetbook.UseCase(name: 'Data Table Component', type: RemixDataTable)
Widget buildDataTableUseCase(BuildContext context) => const _DataTableExample();

class _DataTableExample extends StatefulWidget {
  const _DataTableExample();

  @override
  State<_DataTableExample> createState() => _DataTableExampleState();
}

class _DataTableExampleState extends State<_DataTableExample> {
  RemixDataTableSort _sort = const RemixDataTableSort(
    columnId: 'name',
    direction: RemixDataTableSortDirection.ascending,
  );

  List<_Member> get _rows {
    final rows = [..._members];
    int compare(_Member a, _Member b) => switch (_sort.columnId) {
      'commits' => a.commits.compareTo(b.commits),
      'role' => a.role.compareTo(b.role),
      _ => a.name.compareTo(b.name),
    };
    rows.sort(compare);
    return _sort.direction == RemixDataTableSortDirection.ascending
        ? rows
        : rows.reversed.toList();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: FortalDataTable<_Member>(
        rows: _rows,
        sort: _sort,
        onSortChanged: (sort) => setState(() => _sort = sort),
        columns: [
          RemixDataTableColumn<_Member>(
            id: 'name',
            label: 'Name',
            sortable: true,
            cellBuilder: (context, member) => FortalText(member.name),
          ),
          RemixDataTableColumn<_Member>(
            id: 'role',
            label: 'Role',
            sortable: true,
            cellBuilder: (context, member) => FortalText(member.role),
          ),
          RemixDataTableColumn<_Member>(
            id: 'commits',
            label: 'Commits',
            sortable: true,
            cellBuilder: (context, member) => FortalText('${member.commits}'),
          ),
        ],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Catalog', type: RemixDataTable)
Widget buildDataTableCatalogUseCase(BuildContext context) {
  return CatalogMatrix(
    cellWidth: 300,
    columns: labelsOf(FortalDataTableSize.values),
    rows: labelsOf(FortalDataTableVariant.values),
    cell: (row, column) => SizedBox(
      width: 280,
      child: FortalDataTable<String>(
        rows: const ['Ada', 'Grace'],
        columns: [
          RemixDataTableColumn<String>(
            id: 'name',
            label: 'Name',
            cellBuilder: (context, name) => FortalText(name),
          ),
        ],
        size: FortalDataTableSize.values[column],
        variant: FortalDataTableVariant.values[row],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import 'u_data_table.dart';
import 'u_empty_state.dart';
import 'u_loading.dart';

class TableColumnConfig {
  const TableColumnConfig({
    required this.title,
    required this.width,
    this.alignment = Alignment.centerLeft,
    this.sortable = false,
  });

  final String title;
  final double width;
  final Alignment alignment;
  final bool sortable;
}

class TableHeaderCell extends StatelessWidget {
  const TableHeaderCell({
    super.key,
    required this.title,
    this.isFiltered = false,
    this.onTap,
    this.alignment = Alignment.centerLeft,
  });

  final String title;
  final bool isFiltered;
  final VoidCallback? onTap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isFiltered ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (isFiltered) ...[
          const SizedBox(width: 5),
          Icon(Icons.filter_alt_rounded, size: 14, color: scheme.primary),
          Icon(Icons.keyboard_arrow_down_rounded,
              size: 15, color: scheme.primary),
        ],
      ],
    );
    final child = Align(alignment: alignment, child: content);
    return onTap == null
        ? child
        : InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: child,
            ),
          );
  }
}

class CommonRecordTable extends StatelessWidget {
  const CommonRecordTable({
    super.key,
    required this.columns,
    required this.rowValues,
    this.selectedIndex,
    this.onRowSelect,
    this.onRowLongPress,
    this.onRowSecondaryTap,
    this.isLoading = false,
    this.emptyMessage = 'No records found.',
  });

  final List<Widget> columns;
  final List<List<Widget>> rowValues;
  final int? selectedIndex;
  final void Function(int? index)? onRowSelect;
  final void Function(int index)? onRowLongPress;
  final void Function(int index, TapUpDetails details)? onRowSecondaryTap;
  final bool isLoading;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (isLoading && rowValues.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: ULoading(),
      );
    }
    if (rowValues.isEmpty) {
      return UEmptyState(
        title: emptyMessage,
        icon: Icons.table_rows_rounded,
      );
    }
    return uDataTable(
      columns: columns,
      rowValues: rowValues,
      selectedIndex: selectedIndex,
      onRowSelect: onRowSelect,
      onRowLongPress: onRowLongPress,
      onRowSecondaryTap: onRowSecondaryTap,
    );
  }
}

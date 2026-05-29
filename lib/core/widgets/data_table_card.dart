import 'package:flutter/material.dart';

class DataTableCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final int? sortColumnIndex;
  final bool sortAscending;

  const DataTableCard({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    required this.columns,
    required this.rows,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.sortColumnIndex,
    this.sortAscending = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                      ],
                    ],
                  ),
                ),
                if (action != null) action!,
              ],
            ),
          ),
          const Divider(height: 1),

          // Body
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                    if (onRetry != null) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
                    ]
                  ],
                ),
              ),
            )
          else if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(
                child: Text('No records found', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              ),
            )
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    return ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List.generate(columns.length, (colIndex) {
                                final column = columns[colIndex];
                                final cell = row.cells.length > colIndex ? row.cells[colIndex] : const DataCell(Text(''));
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: DefaultTextStyle(
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                                          child: column.label,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: DefaultTextStyle(
                                          style: const TextStyle(fontSize: 14),
                                          child: cell.child,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  
                  return SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold),
                        dataRowMinHeight: 56,
                        dataRowMaxHeight: 56,
                        sortColumnIndex: sortColumnIndex,
                        sortAscending: sortAscending,
                        columns: columns,
                        rows: rows,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

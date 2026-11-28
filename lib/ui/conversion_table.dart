import 'package:flutter/material.dart';

import '../domain/screen_state.dart';

/// Таблица пересчёта: 24 строки «когда в первом городе столько, во втором…».
class ConversionTable extends StatelessWidget {
  const ConversionTable({
    super.key,
    required this.rows,
    required this.firstCityName,
    required this.secondCityName,
  });

  final List<ConversionRow> rows;
  final String firstCityName;
  final String secondCityName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Когда звонить', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    firstCityName,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    secondCityName,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < rows.length; i++)
              _ConversionRowView(index: i, row: rows[i]),
          ],
        ),
      ),
    );
  }
}

class _ConversionRowView extends StatelessWidget {
  const _ConversionRowView({required this.index, required this.row});

  final int index;
  final ConversionRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: row.isCurrent ? FontWeight.w600 : null,
    );
    return Container(
      key: ValueKey('conversion-row-$index'),
      color: row.isCurrent ? theme.colorScheme.secondaryContainer : null,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text('${row.first.weekday} ${row.first.clock}', style: style),
          ),
          Expanded(
            child: Text(
              '${row.second.weekday} ${row.second.clock}',
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

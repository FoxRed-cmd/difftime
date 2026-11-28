import 'package:flutter/material.dart';

import '../domain/screen_state.dart';
import '../domain/time_format.dart';

/// Заметная плашка знаковой разницы во времени между двумя городами.
///
/// Знак относится ко второму городу: `+` — там позже, `−` — раньше.
class DifferenceBanner extends StatelessWidget {
  const DifferenceBanner({super.key, required this.state});

  final ScreenState state;

  String get _relation {
    final minutes = state.differenceMinutes;
    final first = state.first.city;
    final second = state.second.city;
    if (minutes == 0) {
      return first.id == second.id
          ? 'Второй город — тот же, время совпадает'
          : 'Время в городах совпадает';
    }
    final amount = formatDifferenceAmount(minutes);
    final direction = minutes > 0 ? 'позже' : 'раньше';
    return 'Второй город — ${second.name}: там на $amount $direction';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.swap_vert, color: colors.onPrimaryContainer),
                const SizedBox(width: 8),
                Text(
                  'Разница во времени',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              state.differenceLabel,
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _relation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

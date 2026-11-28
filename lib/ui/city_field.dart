import 'package:flutter/material.dart';

import '../domain/screen_state.dart';

/// Поле выбора города: название, текущее время и подпись часового пояса.
class CityField extends StatelessWidget {
  const CityField({
    super.key,
    required this.label,
    required this.moment,
    required this.onTap,
    required this.onClear,
  });

  /// Подпись поля: «Первый город» или «Второй город».
  final String label;

  /// Время выбранного города; `null` — город не выбран.
  final CityMoment? moment;

  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = moment;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: selected == null
                    ? Row(
                        children: [
                          Icon(
                            Icons.add_location_alt_outlined,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected.city.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selected.clock,
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selected.zoneLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (selected != null)
            IconButton(
              tooltip: 'Очистить',
              icon: const Icon(Icons.close),
              onPressed: onClear,
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/city_search.dart';
import '../domain/city.dart';
import '../domain/screen_state.dart';

/// Нижняя панель поиска города: поле ввода и подсказки с регионами и временем.
class CitySearchSheet extends StatefulWidget {
  const CitySearchSheet({
    super.key,
    required this.cities,
    required this.clock,
    this.title = 'Выберите город',
  });

  final List<City> cities;
  final DateTime Function() clock;
  final String title;

  @override
  State<CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<CitySearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = searchCities(_query, widget.cities);
    final now = widget.clock();
    return FractionallySizedBox(
      heightFactor: 0.85,
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Закрыть',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Поиск города',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildResults(context, results, now)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<City> results, DateTime now) {
    final theme = Theme.of(context);
    if (_query.trim().isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Начните вводить название города',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (results.isEmpty) {
      return Center(
        child: Text(
          'Ничего не найдено',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final city = results[index];
        return ListTile(
          title: Text('${city.name} · ${city.region}'),
          subtitle: Text(cityMomentAt(city, now).clock),
          onTap: () => Navigator.of(context).pop(city),
        );
      },
    );
  }
}

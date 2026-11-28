import 'package:flutter/material.dart';

import 'data/city_repository.dart';
import 'data/selection_store.dart';
import 'domain/city.dart';
import 'ui/home_screen.dart';

/// Корневой виджет приложения.
class TimeShiftApp extends StatelessWidget {
  const TimeShiftApp({
    super.key,
    required this.repository,
    this.store,
    this.initialFirst,
    this.initialSecond,
  });

  static const _seedColor = Color(0xFF1F6F5C);

  final CityRepository repository;

  /// Хранилище выбора городов между запусками.
  final SelectionStore? store;

  /// Восстановленный первый город.
  final City? initialFirst;

  /// Восстановленный второй город.
  final City? initialSecond;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Разница времени',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(
        repository: repository,
        store: store,
        initialFirst: initialFirst,
        initialSecond: initialSecond,
      ),
    );
  }
}

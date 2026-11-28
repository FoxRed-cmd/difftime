import 'package:flutter/material.dart';

import 'data/city_repository.dart';
import 'ui/home_screen.dart';

/// Корневой виджет приложения.
class TimeShiftApp extends StatelessWidget {
  const TimeShiftApp({super.key, required this.repository});

  static const _seedColor = Color(0xFF1F6F5C);

  final CityRepository repository;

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
      home: HomeScreen(repository: repository),
    );
  }
}

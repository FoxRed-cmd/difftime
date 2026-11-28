import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'app.dart';
import 'data/city_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // latest_all обязателен: в базовом наборе нет ссылочных зон, на которых
  // падает часть справочника.
  tzdata.initializeTimeZones();
  final repository = await CityRepository.load(rootBundle);
  runApp(TimeShiftApp(repository: repository));
}

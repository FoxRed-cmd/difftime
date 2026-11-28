import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'package:time_shift/domain/city.dart';
import 'package:time_shift/ui/city_search_sheet.dart';

City city({
  required int id,
  required String name,
  required String region,
  int population = 1000,
}) {
  return City(
    id: id,
    name: name,
    nameLatin: name,
    country: 'RU',
    region: region,
    latitude: 0,
    longitude: 0,
    population: population,
    timeZoneId: 'Europe/Moscow',
  );
}

final kirovRegion = city(
  id: 1,
  name: 'Киров',
  region: 'Кировская область',
  population: 500000,
);
final kirovKaluga = city(
  id: 2,
  name: 'Киров',
  region: 'Калужская область',
  population: 30000,
);

final fixedNow = DateTime.utc(2026, 6, 1, 9, 5);

Future<void> pumpSearchSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: CitySearchSheet(
          cities: [kirovRegion, kirovKaluga],
          clock: () => fixedNow,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('пустой запрос показывает подсказку, а не весь справочник', (
    tester,
  ) async {
    await pumpSearchSheet(tester);

    expect(find.text('Начните вводить название города'), findsOneWidget);
    expect(find.text('Киров · Кировская область'), findsNothing);
  });

  testWidgets('по запросу видны оба Кирова с регионами и временем', (
    tester,
  ) async {
    await pumpSearchSheet(tester);

    await tester.enterText(find.byType(TextField), 'киров');
    await tester.pump();

    expect(find.text('Киров · Кировская область'), findsOneWidget);
    expect(find.text('Киров · Калужская область'), findsOneWidget);
    expect(find.text('12:05'), findsNWidgets(2));
  });

  testWidgets('запрос без совпадений не ломает экран', (tester) async {
    await pumpSearchSheet(tester);

    await tester.enterText(find.byType(TextField), 'Атлантида');
    await tester.pump();

    expect(find.text('Ничего не найдено'), findsOneWidget);
    expect(find.text('Киров · Кировская область'), findsNothing);
  });
}

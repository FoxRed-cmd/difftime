import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'package:time_shift/data/city_repository.dart';
import 'package:time_shift/domain/city.dart';
import 'package:time_shift/ui/about_screen.dart';
import 'package:time_shift/ui/home_screen.dart';

City city({
  required int id,
  required String name,
  required String region,
  required String timeZoneId,
  int population = 0,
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
    timeZoneId: timeZoneId,
  );
}

final moscow = city(
  id: 1,
  name: 'Москва',
  region: 'Москва',
  timeZoneId: 'Europe/Moscow',
);
final anadyr = city(
  id: 2,
  name: 'Анадырь',
  region: 'Чукотский автономный округ',
  timeZoneId: 'Asia/Anadyr',
);

final repository = CityRepository([moscow, anadyr]);
final fixedNow = DateTime.utc(2026, 6, 1, 9, 5);

Future<void> pumpHome(WidgetTester tester, {City? first, City? second}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        repository: repository,
        initialFirst: first,
        initialSecond: second,
        clock: () => fixedNow,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('экран собирается с двумя городами и показывает оба времени', (
    tester,
  ) async {
    await pumpHome(tester, first: moscow, second: anadyr);

    expect(find.text('Разница времени'), findsOneWidget);
    expect(find.text('12:05'), findsOneWidget);
    expect(find.text('21:05'), findsOneWidget);
    expect(find.text('UTC +3, MSK'), findsOneWidget);
    expect(find.text('UTC +12'), findsOneWidget);
  });

  testWidgets('время на экране обновляется каждую секунду', (tester) async {
    var now = DateTime.utc(2026, 6, 1, 9, 5);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          repository: repository,
          initialFirst: moscow,
          initialSecond: anadyr,
          clock: () => now,
        ),
      ),
    );
    expect(find.text('12:05'), findsOneWidget);

    now = DateTime.utc(2026, 6, 1, 9, 6);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('12:06'), findsOneWidget);
  });

  testWidgets('пока выбрано меньше двух городов, видна заглушка', (
    tester,
  ) async {
    await pumpHome(tester, first: moscow);

    expect(find.text('Выберите два города'), findsOneWidget);
  });

  testWidgets(
    'из главного экрана открывается «О приложении» и можно вернуться',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            repository: repository,
            clock: () => fixedNow,
            aboutScreenBuilder: (context) => AboutScreen(
              appVersion: '1.0.0',
              launchLink: (uri) async => true,
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('О приложении'));
      await tester.pumpAndSettle();

      expect(
        find.text('Данные о городах: GeoNames, CC BY 4.0'),
        findsOneWidget,
      );
      expect(find.text('Версия приложения 1.0.0'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Выберите два города'), findsOneWidget);
    },
  );
}

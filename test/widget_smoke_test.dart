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
final kaliningrad = city(
  id: 3,
  name: 'Калининград',
  region: 'Калининградская область',
  timeZoneId: 'Europe/Kaliningrad',
);

final repository = CityRepository([moscow, anadyr, kaliningrad]);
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
    expect(find.text('Разница во времени'), findsNothing);
    expect(find.text('Когда звонить'), findsNothing);
  });

  testWidgets('при двух городах видна плашка разницы', (tester) async {
    await pumpHome(tester, first: moscow, second: anadyr);

    expect(find.text('Разница во времени'), findsOneWidget);
    expect(find.text('+9 часов'), findsOneWidget);
    expect(find.textContaining('Второй город'), findsOneWidget);
    expect(find.textContaining('на 9 часов позже'), findsOneWidget);
    expect(find.text('Выберите два города'), findsNothing);
  });

  testWidgets('плашка показывает, что второй город отстаёт', (tester) async {
    await pumpHome(tester, first: moscow, second: kaliningrad);

    expect(find.text('\u22121 час'), findsOneWidget);
    expect(find.textContaining('Второй город'), findsOneWidget);
    expect(find.textContaining('на 1 час раньше'), findsOneWidget);
  });

  testWidgets('одинаковые города дают ноль на плашке', (tester) async {
    await pumpHome(tester, first: moscow, second: moscow);

    expect(find.text('0'), findsOneWidget);
    expect(find.textContaining('тот же'), findsOneWidget);
  });

  testWidgets(
    'с двумя городами видна таблица на 24 строки с обеими колонками',
    (tester) async {
      await pumpHome(tester, first: moscow, second: anadyr);

      await tester.scrollUntilVisible(find.text('Когда звонить'), 100);

      expect(find.text('Когда звонить'), findsOneWidget);
      expect(find.text('Пн 12:00'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('conversion-row-0')),
          matching: find.text('Пн 21:00'),
        ),
        findsOneWidget,
      );
      for (var i = 0; i < 24; i++) {
        expect(find.byKey(ValueKey('conversion-row-$i')), findsOneWidget);
      }
    },
  );

  testWidgets('текущая строка подсвечена цветом темы', (tester) async {
    await pumpHome(tester, first: moscow, second: anadyr);

    final table = find.text('Когда звонить');
    await tester.scrollUntilVisible(table, 100);
    final scheme = Theme.of(tester.element(table)).colorScheme;

    final current = tester.widget<Container>(
      find.byKey(const ValueKey('conversion-row-0')),
    );
    final other = tester.widget<Container>(
      find.byKey(const ValueKey('conversion-row-1')),
    );

    expect(current.color, scheme.secondaryContainer);
    expect(other.color, isNot(scheme.secondaryContainer));
  });

  testWidgets('таблица прокручивается до последней строки', (tester) async {
    await pumpHome(tester, first: moscow, second: anadyr);

    final lastRow = find.byKey(const ValueKey('conversion-row-23'));
    await tester.ensureVisible(lastRow);
    await tester.pumpAndSettle();

    expect(lastRow, findsOneWidget);
    expect(tester.getRect(lastRow).bottom, lessThanOrEqualTo(600));
  });

  testWidgets('при смене часа таблица переезжает на новый старт', (
    tester,
  ) async {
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
    await tester.scrollUntilVisible(find.text('Пн 12:00'), 100);

    now = DateTime.utc(2026, 6, 1, 10, 10);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Пн 13:00'), findsOneWidget);
    expect(find.text('Пн 12:00'), findsNothing);
  });

  testWidgets(
    '«О приложении» открывается из меню и можно вернуться',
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

      await tester.tap(find.byTooltip('Меню'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('О приложении'));
      await tester.pumpAndSettle();

      expect(
        find.text('Данные о городах: GeoNames, CC BY 4.0'),
        findsOneWidget,
      );
      expect(find.text('Версия приложения 1.0.0'), findsOneWidget);
      expect(find.text('© GeoNames.org, 2026'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Выберите два города'), findsOneWidget);
    },
  );
}

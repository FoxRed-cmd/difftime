import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'package:time_shift/data/city_repository.dart';
import 'package:time_shift/data/selection_store.dart';
import 'package:time_shift/domain/city.dart';
import 'package:time_shift/app.dart';
import 'package:time_shift/ui/home_screen.dart';

City city({required int id, required String name, required String timeZoneId}) {
  return City(
    id: id,
    name: name,
    nameLatin: name,
    country: 'RU',
    region: 'Регион',
    latitude: 0,
    longitude: 0,
    population: 0,
    timeZoneId: timeZoneId,
  );
}

final moscow = city(id: 1, name: 'Москва', timeZoneId: 'Europe/Moscow');
final anadyr = city(id: 2, name: 'Анадырь', timeZoneId: 'Asia/Anadyr');
final repository = CityRepository([moscow, anadyr]);
final fixedNow = DateTime.utc(2026, 6, 1, 9, 5);

class FakeSelectionStore implements SelectionStore {
  SelectedCityIds? saved;

  @override
  Future<SelectedCityIds> load() async => saved ?? const SelectedCityIds();

  @override
  Future<void> save(SelectedCityIds ids) async {
    saved = ids;
  }
}

Future<void> pumpHome(
  WidgetTester tester, {
  required FakeSelectionStore store,
  City? first,
  City? second,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        repository: repository,
        store: store,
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

  testWidgets('сохранённая пара показывается сразу при открытии', (tester) async {
    await pumpHome(
      tester,
      store: FakeSelectionStore(),
      first: moscow,
      second: anadyr,
    );

    expect(find.text('Москва'), findsOneWidget);
    expect(find.text('Анадырь'), findsOneWidget);
    expect(find.text('12:05'), findsOneWidget);
    expect(find.text('21:05'), findsOneWidget);
    expect(find.text('Выберите два города'), findsNothing);
  });

  testWidgets('выбор города сразу сохраняется', (tester) async {
    final store = FakeSelectionStore();
    await pumpHome(tester, store: store, first: moscow);

    await tester.tap(find.text('Второй город'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Анадырь');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Анадырь · Регион').last);
    await tester.pumpAndSettle();

    expect(store.saved?.first, 1);
    expect(store.saved?.second, 2);
  });

  testWidgets('очистка поля сразу сохраняется', (tester) async {
    final store = FakeSelectionStore();
    await pumpHome(tester, store: store, first: moscow, second: anadyr);

    await tester.tap(find.byTooltip('Очистить').first);
    await tester.pumpAndSettle();

    expect(store.saved?.first, isNull);
    expect(store.saved?.second, 2);
  });

  testWidgets('приложение показывает восстановленную пару', (tester) async {
    await tester.pumpWidget(
      TimeShiftApp(
        repository: repository,
        store: FakeSelectionStore(),
        initialFirst: moscow,
        initialSecond: anadyr,
      ),
    );
    await tester.pump();

    expect(find.text('Москва'), findsOneWidget);
    expect(find.text('Анадырь'), findsOneWidget);
  });
}

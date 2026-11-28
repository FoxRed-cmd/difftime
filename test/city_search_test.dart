import 'package:flutter_test/flutter_test.dart';

import 'package:time_shift/data/city_search.dart';
import 'package:time_shift/domain/city.dart';

City city({
  required int id,
  required String name,
  String? nameLatin,
  String region = 'Кировская область',
  int population = 1000,
}) {
  return City(
    id: id,
    name: name,
    nameLatin: nameLatin ?? name,
    country: 'RU',
    region: region,
    latitude: 0,
    longitude: 0,
    population: population,
    timeZoneId: 'Europe/Moscow',
  );
}

final cities = [
  city(id: 1, name: 'Киров', population: 500000),
  city(id: 2, name: 'Кирово-Чепецк', population: 70000),
  city(id: 3, name: 'Москва', population: 10000000),
  city(id: 4, name: 'Киров', region: 'Калужская область', population: 30000),
  city(
    id: 5,
    name: 'Киселёвск',
    region: 'Кемеровская область',
    population: 83000,
  ),
  city(id: 6, name: 'Киселевск', region: 'Тульская область', population: 5000),
  city(
    id: 7,
    name: 'Новокировск',
    region: 'Свердловская область',
    population: 900000,
  ),
];

void main() {
  test('находит город по подстроке без учёта регистра', () {
    final result = searchCities('КИРОВ', cities);

    expect(result.map((c) => c.id), [1, 2, 4, 7]);
  });

  test('совпадение с начала названия выше совпадения в середине', () {
    final result = searchCities('киров', cities);

    expect(result.map((c) => c.id), [1, 2, 4, 7]);
  });

  test('внутри группы сортирует по населению по убыванию', () {
    final result = searchCities('киров', cities);

    expect(
      result.take(3).map((c) => c.population),
      orderedEquals([500000, 70000, 30000]),
    );
  });

  test('при равном населении сортирует по названию', () {
    final tied = [
      city(id: 20, name: 'Борск', population: 100),
      city(id: 21, name: 'Абаканск', population: 100),
    ];

    expect(searchCities('ск', tied).map((c) => c.id), [21, 20]);
  });

  test('находит совпадение в середине названия', () {
    final result = searchCities('чепецк', cities);

    expect(result.map((c) => c.id), [2]);
  });

  test('находит Киселёвск по запросу без ё', () {
    final result = searchCities('киселевск', cities);

    expect(result.map((c) => c.id), contains(5));
  });

  test('находит Киселевск по запросу с ё', () {
    final result = searchCities('киселёвск', cities);

    expect(result.map((c) => c.id), contains(6));
  });

  test('находит оба Кирова и различает их регионом', () {
    final kirovs = searchCities(
      'киров',
      cities,
    ).where((city) => city.name == 'Киров');

    expect(kirovs.map((c) => c.region), {
      'Кировская область',
      'Калужская область',
    });
  });

  test('латиница не ищется', () {
    final latin = [city(id: 10, name: 'Киров', nameLatin: 'Kirov')];

    expect(searchCities('Kirov', latin), isEmpty);
  });

  test('обрезает пробелы вокруг запроса', () {
    final result = searchCities('  москва  ', cities);

    expect(result.map((c) => c.id), [3]);
  });

  test('пустой запрос ничего не возвращает', () {
    expect(searchCities('', cities), isEmpty);
    expect(searchCities('   ', cities), isEmpty);
  });

  test('несуществующий город даёт пустой список', () {
    expect(searchCities('Город-которого-нет', cities), isEmpty);
  });
}

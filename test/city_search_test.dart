import 'package:flutter_test/flutter_test.dart';

import 'package:time_shift/data/city_search.dart';
import 'package:time_shift/domain/city.dart';

City city({
  required int id,
  required String name,
  String region = 'Кировская область',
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

final cities = [
  city(id: 1, name: 'Киров', population: 500000),
  city(id: 2, name: 'Кирово-Чепецк', population: 70000),
  city(id: 3, name: 'Москва', population: 10000000),
  city(id: 4, name: 'Киров', region: 'Калужская область', population: 30000),
];

void main() {
  test('находит город по подстроке без учёта регистра', () {
    final result = searchCities('КИРОВ', cities);

    expect(result.map((c) => c.id), [1, 2, 4]);
  });

  test('находит совпадение в середине названия', () {
    final result = searchCities('чепецк', cities);

    expect(result.map((c) => c.id), [2]);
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

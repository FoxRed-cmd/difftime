import '../domain/city.dart';

/// Поиск города по русскому названию.
///
/// Запрос и названия нормализуются: обрезаются пробелы, регистр не важен,
/// `ё` и `е` взаимозаменяемы. Пустой запрос ничего не возвращает.
/// Совпадения с начала названия идут раньше совпадений в середине; внутри
/// группы результаты упорядочены по населению по убыванию, затем по названию.
List<City> searchCities(String query, Iterable<City> cities) {
  final needle = _normalize(query);
  if (needle.isEmpty) {
    return const [];
  }
  final matches = cities
      .where((city) => _normalize(city.name).contains(needle))
      .toList()
    ..sort((a, b) {
      final aStarts = _normalize(a.name).startsWith(needle);
      final bStarts = _normalize(b.name).startsWith(needle);
      if (aStarts != bStarts) {
        return aStarts ? -1 : 1;
      }
      final byPopulation = b.population.compareTo(a.population);
      return byPopulation != 0 ? byPopulation : a.name.compareTo(b.name);
    });
  return matches;
}

String _normalize(String value) =>
    value.trim().toLowerCase().replaceAll('ё', 'е');

import '../domain/city.dart';

/// Поиск города по русскому названию.
///
/// Запрос обрезается и сравнивается без учёта регистра; пустой запрос ничего
/// не возвращает. Результаты упорядочены по населению по убыванию.
List<City> searchCities(String query, Iterable<City> cities) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return const [];
  }
  final matches =
      cities.where((city) => city.name.toLowerCase().contains(needle)).toList()
        ..sort((a, b) {
          final byPopulation = b.population.compareTo(a.population);
          return byPopulation != 0 ? byPopulation : a.name.compareTo(b.name);
        });
  return matches;
}

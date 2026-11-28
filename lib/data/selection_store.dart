import 'package:shared_preferences/shared_preferences.dart';

import '../domain/city.dart';
import 'city_repository.dart';

/// Идентификаторы выбранных городов; `null` — поле пустое.
class SelectedCityIds {
  const SelectedCityIds({this.first, this.second});

  final int? first;
  final int? second;
}

/// Сохранение выбора городов между запусками.
abstract class SelectionStore {
  Future<SelectedCityIds> load();

  Future<void> save(SelectedCityIds ids);
}

/// Хранит выбор в локальных настройках устройства.
class SharedPreferencesSelectionStore implements SelectionStore {
  static const firstKey = 'first_city_id';
  static const secondKey = 'second_city_id';

  @override
  Future<SelectedCityIds> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SelectedCityIds(
      first: prefs.getInt(firstKey),
      second: prefs.getInt(secondKey),
    );
  }

  @override
  Future<void> save(SelectedCityIds ids) async {
    final prefs = await SharedPreferences.getInstance();
    await _write(prefs, firstKey, ids.first);
    await _write(prefs, secondKey, ids.second);
  }

  Future<void> _write(SharedPreferences prefs, String key, int? value) {
    return value == null ? prefs.remove(key) : prefs.setInt(key, value);
  }
}

/// Города, восстановленные по сохранённым идентификаторам.
class SelectedCities {
  const SelectedCities({this.first, this.second});

  final City? first;
  final City? second;
}

/// Находит сохранённые города в справочнике.
///
/// Идентификатор, которого нет в справочнике, даёт `null` в поле
/// и не бросает исключение.
SelectedCities resolveSelectedCities(
  SelectedCityIds ids,
  CityRepository repository,
) {
  final first = ids.first;
  final second = ids.second;
  return SelectedCities(
    first: first == null ? null : repository.byId(first),
    second: second == null ? null : repository.byId(second),
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_shift/data/city_repository.dart';
import 'package:time_shift/data/selection_store.dart';
import 'package:time_shift/domain/city.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('сохраняет и восстанавливает пару городов', () async {
    final store = SharedPreferencesSelectionStore();

    await store.save(const SelectedCityIds(first: 524901, second: 560756));
    final loaded = await store.load();

    expect(loaded.first, 524901);
    expect(loaded.second, 560756);
  });

  test('очистка поля сохраняется как отсутствие идентификатора', () async {
    final store = SharedPreferencesSelectionStore();

    await store.save(const SelectedCityIds(first: 524901, second: 560756));
    await store.save(const SelectedCityIds(first: 524901));
    final loaded = await store.load();

    expect(loaded.first, 524901);
    expect(loaded.second, isNull);
  });

  test('сохранённые идентификаторы превращаются в города', () {
    final selected = resolveSelectedCities(
      const SelectedCityIds(first: 1, second: 2),
      repository,
    );

    expect(selected.first, moscow);
    expect(selected.second, anadyr);
  });

  test('неизвестный идентификатор оставляет поле пустым', () {
    final selected = resolveSelectedCities(
      const SelectedCityIds(first: 1, second: 999),
      repository,
    );

    expect(selected.first, moscow);
    expect(selected.second, isNull);
  });
}

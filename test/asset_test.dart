import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:time_shift/data/city_repository.dart';

/// Проверка настоящего ассета, а не справочника из нескольких строк в тесте:
/// так ловится рассинхрон данных с базой поясов, который иначе всплыл бы
/// только на устройстве.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('поставляемый справочник грузится, у всех городов разрешается пояс', () async {
    tzdata.initializeTimeZones();

    final repository = await CityRepository.load(rootBundle);

    expect(repository.all, hasLength(5346));
    for (final city in repository.all) {
      expect(city.name.trim(), isNotEmpty, reason: 'пустое имя у ${city.id}');
      expect(city.timeZoneId, isNotEmpty, reason: 'пустой пояс у ${city.id}');
      expect(
        () => tz.getLocation(city.timeZoneId),
        returnsNormally,
        reason: 'пояс ${city.timeZoneId} у ${city.id} не найден',
      );
    }

    final zones = repository.all.map((city) => city.timeZoneId).toSet();
    expect(zones, hasLength(24));
    expect(zones, isNot(contains('Europe/Kyiv')));
  });
}

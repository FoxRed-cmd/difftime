import 'package:flutter/services.dart';

import '../domain/city.dart';

/// Справочник городов, загруженный из ассета.
class CityRepository {
  CityRepository(this.all) : _byId = {for (final city in all) city.id: city};

  static const assetPath = 'assets/cities.tsv';

  final List<City> all;
  final Map<int, City> _byId;

  City? byId(int id) => _byId[id];

  /// Читает TSV без заголовка: 9 колонок, разделитель — табуляция.
  static CityRepository fromTsv(String text) {
    final cities = <City>[];
    for (final line in text.split('\n')) {
      if (line.trim().isEmpty) {
        continue;
      }
      final columns = line.split('\t');
      if (columns.length < 9) {
        continue;
      }
      final id = int.tryParse(columns[0]);
      final latitude = double.tryParse(columns[5]);
      final longitude = double.tryParse(columns[6]);
      final population = int.tryParse(columns[7]);
      if (id == null ||
          latitude == null ||
          longitude == null ||
          population == null) {
        continue;
      }
      cities.add(
        City(
          id: id,
          name: columns[1],
          nameLatin: columns[2],
          country: columns[3],
          region: columns[4],
          latitude: latitude,
          longitude: longitude,
          population: population,
          timeZoneId: columns[8],
        ),
      );
    }
    return CityRepository(cities);
  }

  /// Загружает справочник из ассета приложения.
  static Future<CityRepository> load(AssetBundle bundle) async {
    final text = await bundle.loadString(assetPath);
    return fromTsv(text);
  }
}

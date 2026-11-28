/// Запись справочника городов.
class City {
  const City({
    required this.id,
    required this.name,
    required this.nameLatin,
    required this.country,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.population,
    required this.timeZoneId,
  });

  /// Идентификатор места в GeoNames.
  final int id;

  /// Русское название.
  final String name;

  final String nameLatin;

  /// Код страны: `RU` или `UA`.
  final String country;

  /// Русское название региона.
  final String region;

  final double latitude;
  final double longitude;

  /// Население по данным GeoNames; `0` означает «неизвестно».
  final int population;

  /// Имя часового пояса IANA, например `Europe/Moscow`.
  final String timeZoneId;

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'City($id, $name, $region)';
}

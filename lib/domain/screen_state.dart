import 'package:timezone/timezone.dart' as tz;

import 'city.dart';
import 'time_format.dart';

/// Время одного города в конкретный момент.
class CityMoment {
  const CityMoment({
    required this.city,
    required this.local,
    required this.clock,
    required this.zoneLabel,
  });

  final City city;

  /// Текущий момент в часовом поясе города.
  final tz.TZDateTime local;

  /// `ЧЧ:ММ`.
  final String clock;

  /// `UTC +3, MSK`.
  final String zoneLabel;
}

/// Одна сторона строки таблицы: город в момент этой строки.
class ConversionSide {
  const ConversionSide({
    required this.local,
    required this.clock,
    required this.weekday,
  });

  /// Момент строки в часовом поясе этой стороны.
  final tz.TZDateTime local;

  /// `ЧЧ:ММ`.
  final String clock;

  /// Сокращённый день недели (`Пн`…`Вс`).
  final String weekday;
}

/// Строка таблицы пересчёта: один и тот же абсолютный момент в обоих поясах.
class ConversionRow {
  const ConversionRow({
    required this.first,
    required this.second,
    required this.isCurrent,
  });

  /// Первый город в момент строки.
  final ConversionSide first;

  /// Второй город в тот же момент.
  final ConversionSide second;

  /// Строка содержит текущий момент.
  final bool isCurrent;
}

/// Состояние экрана для двух городов в конкретный момент.
class ScreenState {
  const ScreenState({
    required this.first,
    required this.second,
    required this.differenceMinutes,
    required this.differenceLabel,
    required this.rows,
  });

  final CityMoment first;
  final CityMoment second;

  /// Разность смещений поясов в текущем моменте:
  /// `second.offset − first.offset`, в минутах.
  final int differenceMinutes;

  /// Знаковая разница для показа: `+2 часа`, `−9 часов`, `0`.
  final String differenceLabel;

  /// Таблица пересчёта на 24 часа вперёд от текущего часа первого города.
  final List<ConversionRow> rows;
}

/// Время города [city] в момент [now].
///
/// Чистая функция: [now] передаётся снаружи, `DateTime.now()` не вызывается.
CityMoment cityMomentAt(City city, DateTime now) {
  final location = tz.getLocation(city.timeZoneId);
  final local = tz.TZDateTime.from(now, location);
  return CityMoment(
    city: city,
    local: local,
    clock: formatClock(local),
    zoneLabel: formatZoneLabel(local),
  );
}

/// Таблица пересчёта: 24 строки от текущего часа [first] с шагом в час.
///
/// Строка `i` — момент «текущий час первого города плюс `i` часов» как
/// абсолютная длительность, поэтому смена суток и переходы поясов видны
/// прямо в таблице.
List<ConversionRow> buildConversionRows(City first, City second, DateTime now) {
  final firstLocation = tz.getLocation(first.timeZoneId);
  final secondLocation = tz.getLocation(second.timeZoneId);
  final nowInFirst = tz.TZDateTime.from(now, firstLocation);
  final start = tz.TZDateTime(
    firstLocation,
    nowInFirst.year,
    nowInFirst.month,
    nowInFirst.day,
    nowInFirst.hour,
  );

  return [
    for (var i = 0; i < 24; i++)
      _rowAt(start.add(Duration(hours: i)), firstLocation, secondLocation, now),
  ];
}

ConversionRow _rowAt(
  tz.TZDateTime moment,
  tz.Location firstLocation,
  tz.Location secondLocation,
  DateTime now,
) {
  final firstLocal = tz.TZDateTime.from(moment, firstLocation);
  final secondLocal = tz.TZDateTime.from(moment, secondLocation);
  final rowEnd = moment.add(const Duration(hours: 1));
  return ConversionRow(
    first: ConversionSide(
      local: firstLocal,
      clock: formatClock(firstLocal),
      weekday: weekdayShort(firstLocal),
    ),
    second: ConversionSide(
      local: secondLocal,
      clock: formatClock(secondLocal),
      weekday: weekdayShort(secondLocal),
    ),
    isCurrent: !now.isBefore(moment) && now.isBefore(rowEnd),
  );
}

/// Главный шов: состояние экрана из первого города, второго города и момента.
ScreenState buildScreenState({
  required City first,
  required City second,
  required DateTime now,
}) {
  final firstMoment = cityMomentAt(first, now);
  final secondMoment = cityMomentAt(second, now);
  final differenceMinutes =
      secondMoment.local.timeZoneOffset.inMinutes -
      firstMoment.local.timeZoneOffset.inMinutes;
  return ScreenState(
    first: firstMoment,
    second: secondMoment,
    differenceMinutes: differenceMinutes,
    differenceLabel: formatDifference(differenceMinutes),
    rows: buildConversionRows(first, second, now),
  );
}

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

/// Состояние экрана для двух городов в конкретный момент.
class ScreenState {
  const ScreenState({
    required this.first,
    required this.second,
    required this.differenceMinutes,
    required this.differenceLabel,
  });

  final CityMoment first;
  final CityMoment second;

  /// Разность смещений поясов в текущем моменте:
  /// `second.offset − first.offset`, в минутах.
  final int differenceMinutes;

  /// Знаковая разница для показа: `+2 часа`, `−9 часов`, `0`.
  final String differenceLabel;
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
  );
}

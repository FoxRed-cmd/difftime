import 'package:timezone/timezone.dart' as tz;

/// Время в формате `ЧЧ:ММ`, 24 часа, с ведущим нулём.
String formatClock(DateTime moment) {
  final hours = moment.hour.toString().padLeft(2, '0');
  final minutes = moment.minute.toString().padLeft(2, '0');
  return '$hours:$minutes';
}

/// Сокращённый день недели: `Пн`, `Вт`, …, `Вс`.
String weekdayShort(DateTime moment) => _weekdaysShort[moment.weekday - 1];

const _weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// Подпись часового пояса вида `UTC +3, MSK`.
///
/// Аббревиатура добавляется только для осмысленных российских обозначений;
/// `EET`, `+12` и подобные не показываются.
String formatZoneLabel(tz.TZDateTime local) {
  final totalMinutes = local.timeZoneOffset.inMinutes;
  final sign = totalMinutes < 0 ? '\u2212' : '+';
  final absolute = totalMinutes.abs();
  final hours = absolute ~/ 60;
  final minutes = absolute % 60;
  final offset = minutes == 0
      ? '$sign$hours'
      : '$sign$hours:${minutes.toString().padLeft(2, '0')}';
  final abbreviation = local.timeZoneName;
  final suffix = _meaningfulAbbreviations.contains(abbreviation)
      ? ', $abbreviation'
      : '';
  return 'UTC $offset$suffix';
}

/// Аббревиатуры, которые понятны русскоязычному пользователю.
const _meaningfulAbbreviations = {'MSK'};

/// Знаковая разница во времени: `+2 часа`, `−9 часов`, `0`.
///
/// [minutes] — разность смещений часовых поясов: положительная, когда
/// второй город впереди первого.
String formatDifference(int minutes) {
  if (minutes == 0) {
    return '0';
  }
  final sign = minutes < 0 ? '\u2212' : '+';
  return '$sign${formatDifferenceAmount(minutes)}';
}

/// Величина разницы без знака: `2 часа`, `5 часов 30 минут`.
String formatDifferenceAmount(int minutes) {
  final absolute = minutes.abs();
  final hours = absolute ~/ 60;
  final rest = absolute % 60;
  final parts = <String>[
    if (hours > 0) '$hours ${pluralRu(hours, 'час', 'часа', 'часов')}',
    if (rest > 0) '$rest ${pluralRu(rest, 'минута', 'минуты', 'минут')}',
  ];
  return parts.join(' ');
}

/// Русское склонение по числу: `1 час`, `2 часа`, `5 часов`.
String pluralRu(int n, String one, String few, String many) {
  final mod100 = n % 100;
  if (mod100 >= 11 && mod100 <= 14) {
    return many;
  }
  return switch (n % 10) {
    1 => one,
    2 || 3 || 4 => few,
    _ => many,
  };
}

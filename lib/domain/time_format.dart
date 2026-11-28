import 'package:timezone/timezone.dart' as tz;

/// Время в формате `ЧЧ:ММ`, 24 часа, с ведущим нулём.
String formatClock(DateTime moment) {
  final hours = moment.hour.toString().padLeft(2, '0');
  final minutes = moment.minute.toString().padLeft(2, '0');
  return '$hours:$minutes';
}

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

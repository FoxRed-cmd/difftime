import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:time_shift/domain/city.dart';
import 'package:time_shift/domain/screen_state.dart';

City city({
  required int id,
  required String name,
  required String region,
  required String timeZoneId,
  int population = 0,
}) {
  return City(
    id: id,
    name: name,
    nameLatin: name,
    country: 'RU',
    region: region,
    latitude: 0,
    longitude: 0,
    population: population,
    timeZoneId: timeZoneId,
  );
}

final moscow = city(
  id: 1,
  name: 'Москва',
  region: 'Москва',
  timeZoneId: 'Europe/Moscow',
);
final anadyr = city(
  id: 2,
  name: 'Анадырь',
  region: 'Чукотский автономный округ',
  timeZoneId: 'Asia/Anadyr',
);
final kaliningrad = city(
  id: 3,
  name: 'Калининград',
  region: 'Калининградская область',
  timeZoneId: 'Europe/Kaliningrad',
);
final kamchatka = city(
  id: 4,
  name: 'Петропавловск-Камчатский',
  region: 'Камчатский край',
  timeZoneId: 'Asia/Kamchatka',
);
final vladivostok = city(
  id: 5,
  name: 'Владивосток',
  region: 'Приморский край',
  timeZoneId: 'Asia/Vladivostok',
);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('время в городах берётся из их часовых поясов', () {
    final state = buildScreenState(
      first: moscow,
      second: anadyr,
      now: DateTime.utc(2026, 6, 1, 9, 5),
    );

    expect(state.first.clock, '12:05');
    expect(state.second.clock, '21:05');
  });

  test('подпись пояса Москвы содержит смещение и аббревиатуру', () {
    final state = buildScreenState(
      first: moscow,
      second: anadyr,
      now: DateTime.utc(2026, 6, 1, 9, 5),
    );

    expect(state.first.zoneLabel, 'UTC +3, MSK');
  });

  test('подпись пояса Анадыря без аббревиатуры', () {
    final state = buildScreenState(
      first: anadyr,
      second: moscow,
      now: DateTime.utc(2026, 6, 1, 9, 5),
    );

    expect(state.first.zoneLabel, 'UTC +12');
  });

  test('подпись пояса Калининграда без аббревиатуры восточноевропейского '
      'времени', () {
    final state = buildScreenState(
      first: kaliningrad,
      second: moscow,
      now: DateTime.utc(2026, 6, 1, 9, 5),
    );

    expect(state.first.zoneLabel, 'UTC +2');
  });

  test('момент города сохраняет исходный абсолютный момент', () {
    final now = DateTime.utc(2026, 1, 15, 23, 40);
    final state = buildScreenState(first: moscow, second: anadyr, now: now);

    expect(
      state.first.local.millisecondsSinceEpoch,
      now.millisecondsSinceEpoch,
    );
    expect(
      state.second.local.millisecondsSinceEpoch,
      now.millisecondsSinceEpoch,
    );
    expect(state.first.local, isA<tz.TZDateTime>());
  });

  test(
    'таблица начинается с текущего часа первого города, длиной 24 строки',
    () {
      final state = buildScreenState(
        first: moscow,
        second: anadyr,
        now: DateTime.utc(2026, 1, 15, 20, 30),
      );

      expect(state.rows, hasLength(24));
      expect(state.rows.first.first.clock, '23:00');
      expect(state.rows.first.second.clock, '08:00');
      expect(
        state.rows.last.first.local.difference(state.rows.first.first.local),
        const Duration(hours: 23),
      );
      expect(
        state.rows.last.second.local.difference(state.rows.first.second.local),
        const Duration(hours: 23),
      );
    },
  );

  test('в строках сокращённый день недели, смена дня видна в таблице', () {
    final state = buildScreenState(
      first: moscow,
      second: anadyr,
      now: DateTime.utc(2026, 1, 17, 20, 30),
    );

    expect(state.rows.first.first.weekday, 'Сб');
    expect(state.rows.first.second.weekday, 'Вс');
    expect(state.rows[1].first.weekday, 'Вс');
    expect(state.rows[1].second.weekday, 'Вс');
    expect(
      state.rows.map((row) => row.first.weekday).toSet(),
      containsAll(<String>['Сб', 'Вс']),
    );
  });

  test(
    'подсвечена ровно одна строка — та, в которую попадает текущий момент',
    () {
      final state = buildScreenState(
        first: moscow,
        second: anadyr,
        now: DateTime.utc(2026, 1, 15, 20, 30),
      );

      expect(state.rows.where((row) => row.isCurrent), hasLength(1));
      expect(state.rows.first.isCurrent, isTrue);
    },
  );

  test('около полуночи дни недели верны в обеих колонках', () {
    final state = buildScreenState(
      first: moscow,
      second: anadyr,
      now: DateTime.utc(2026, 1, 15, 20, 0),
    );

    expect(state.rows.first.first.clock, '23:00');
    expect(state.rows.first.first.weekday, 'Чт');
    expect(state.rows.first.second.clock, '08:00');
    expect(state.rows.first.second.weekday, 'Пт');
  });

  test('получасовой пояс подписывается с минутами', () {
    final kolkata = city(
      id: 4,
      name: 'Калькутта',
      region: 'Западная Бенгалия',
      timeZoneId: 'Asia/Kolkata',
    );

    final state = buildScreenState(
      first: kolkata,
      second: moscow,
      now: DateTime.utc(2026, 6, 1, 9, 5),
    );

    expect(state.first.zoneLabel, 'UTC +5:30');
  });

  test('разница считается по смещениям поясов, а не вычитанием дат', () {
    final state = buildScreenState(
      first: moscow,
      second: kaliningrad,
      now: DateTime.utc(2026, 6, 1, 12),
    );

    expect(state.differenceMinutes, -60);
    expect(state.differenceLabel, '\u22121 час');
  });

  test('разница от Калининграда до Камчатки — плюс 10 часов', () {
    final state = buildScreenState(
      first: kaliningrad,
      second: kamchatka,
      now: DateTime.utc(2026, 6, 1, 12),
    );

    expect(state.differenceMinutes, 600);
    expect(state.differenceLabel, '+10 часов');
  });

  test('разница от Москвы до Анадыря — плюс 9 часов', () {
    final state = buildScreenState(
      first: moscow,
      second: anadyr,
      now: DateTime.utc(2026, 6, 1, 12),
    );

    expect(state.differenceMinutes, 540);
    expect(state.differenceLabel, '+9 часов');
  });

  test('разница от Владивостока до Калининграда — минус 8 часов', () {
    // В смещениях 2026 года Владивосток — UTC+10, Калининград — UTC+2.
    final state = buildScreenState(
      first: vladivostok,
      second: kaliningrad,
      now: DateTime.utc(2026, 6, 1, 12),
    );

    expect(state.differenceMinutes, -480);
    expect(state.differenceLabel, '\u22128 часов');
  });

  test('одинаковые города дают ноль без ошибки', () {
    final state = buildScreenState(
      first: moscow,
      second: moscow,
      now: DateTime.utc(2026, 6, 1, 12),
    );

    expect(state.differenceMinutes, 0);
    expect(state.differenceLabel, '0');
  });

  test('разница не меняется через полночь и сутки', () {
    // 23:30 по Москве — это 20:30 UTC, у Калининграда 22:30.
    final state = buildScreenState(
      first: moscow,
      second: kaliningrad,
      now: DateTime.utc(2026, 6, 1, 20, 30),
    );

    expect(state.first.clock, '23:30');
    expect(state.second.clock, '22:30');
    expect(state.differenceMinutes, -60);
    expect(state.differenceLabel, '\u22121 час');
  });
}

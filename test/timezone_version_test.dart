import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:time_shift/ui/about_screen.dart';

/// Версия пакета `timezone` → версия поставляемой им базы часовых поясов.
///
/// Обновляя зависимость, сверьте базу и допишите строку сюда; тест упадёт,
/// пока константа в `about_screen.dart` не приведена в соответствие.
const knownDatabaseVersions = <String, String>{'0.11.2': '2026e'};

/// Версии пакетов из `pubspec.lock`.
Map<String, String> lockedVersions(String lockText) {
  final versions = <String, String>{};
  String? package;
  for (final line in lockText.split('\n')) {
    final name = RegExp(r'^  ([a-z0-9_]+):$').firstMatch(line);
    if (name != null) {
      package = name.group(1);
      continue;
    }
    final version = RegExp(r'^    version: "([^"]+)"$').firstMatch(line);
    if (version != null && package != null) {
      versions[package] = version.group(1)!;
    }
  }
  return versions;
}

void main() {
  test('версия базы поясов соответствует версии пакета timezone', () {
    final lock = File('pubspec.lock');
    expect(
      lock.existsSync(),
      isTrue,
      reason: 'flutter test запускается из корня проекта, где лежит pubspec.lock',
    );

    final versions = lockedVersions(lock.readAsStringSync());
    final timezoneVersion = versions['timezone'];
    expect(timezoneVersion, isNotNull, reason: 'в pubspec.lock нет пакета timezone');

    expect(
      knownDatabaseVersions,
      contains(timezoneVersion),
      reason:
          'пакет timezone $timezoneVersion ещё не сверен с базой поясов: '
          'проверьте её версию и допишите пару в knownDatabaseVersions',
    );
    expect(
      timeZoneDatabaseVersion,
      knownDatabaseVersions[timezoneVersion],
      reason:
          'пакет timezone $timezoneVersion поставляет базу '
          '${knownDatabaseVersions[timezoneVersion]}, а экран «О приложении» '
          'показывает $timeZoneDatabaseVersion',
    );
  });
}

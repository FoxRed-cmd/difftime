import 'package:flutter_test/flutter_test.dart';

import 'package:time_shift/domain/time_format.dart';

void main() {
  test('положительная разница в целых часах', () {
    expect(formatDifference(120), '+2 часа');
  });

  test('отрицательная разница и ноль', () {
    expect(formatDifference(-540), '\u22129 часов');
    expect(formatDifference(0), '0');
  });

  test('склонение часов по русским правилам', () {
    expect(formatDifference(60), '+1 час');
    expect(formatDifference(180), '+3 часа');
    expect(formatDifference(300), '+5 часов');
    expect(formatDifference(1260), '+21 час');
    expect(formatDifference(1320), '+22 часа');
  });

  test('нецелые часы показываются с минутами', () {
    expect(formatDifference(330), '+5 часов 30 минут');
    expect(formatDifference(-330), '\u22125 часов 30 минут');
    expect(formatDifference(90), '+1 час 30 минут');
    expect(formatDifference(30), '+30 минут');
    expect(formatDifference(301), '+5 часов 1 минута');
  });

  test('разница больше суток по модулю не ломает формат', () {
    expect(formatDifference(1500), '+25 часов');
    expect(formatDifference(-1500), '\u221225 часов');
  });
}

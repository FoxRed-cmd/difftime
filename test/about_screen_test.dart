import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:time_shift/ui/about_screen.dart';

Widget aboutScreen({String version = '1.0.0', void Function(Uri)? onOpen}) {
  return MaterialApp(
    home: AboutScreen(
      appVersion: version,
      launchLink: (uri) async {
        onOpen?.call(uri);
        return true;
      },
    ),
  );
}

void main() {
  testWidgets('экран показывает название, версии и атрибуцию данных', (
    tester,
  ) async {
    await tester.pumpWidget(aboutScreen());

    expect(find.text('Разница времени'), findsOneWidget);
    expect(find.text('Версия приложения 1.0.0'), findsOneWidget);
    expect(find.text('База часовых поясов: 2026e'), findsOneWidget);
    expect(find.text('Данные о городах: GeoNames, CC BY 4.0'), findsOneWidget);
    expect(find.text('© GeoNames.org, 2026'), findsOneWidget);
  });

  testWidgets('экран помечает, что данные модифицированы', (tester) async {
    await tester.pumpWidget(aboutScreen());

    expect(find.textContaining('Данные модифицированы'), findsOneWidget);
    expect(find.textContaining('подвыборка'), findsOneWidget);
    expect(find.textContaining('русские названия'), findsOneWidget);
  });

  testWidgets('ссылки открываются через переданный лаунчер', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(aboutScreen(onOpen: opened.add));

    await tester.tap(find.text('GeoNames.org'));
    await tester.pump();
    await tester.tap(find.text('CC BY 4.0'));
    await tester.pump();

    expect(opened, [
      Uri.parse('https://www.geonames.org/'),
      Uri.parse('https://creativecommons.org/licenses/by/4.0/'),
    ]);
  });
}

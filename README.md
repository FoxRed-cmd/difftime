# Разница времени

[![CI](https://github.com/FoxRed-cmd/difftime/actions/workflows/ci.yml/badge.svg)](https://github.com/FoxRed-cmd/difftime/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/FoxRed-cmd/difftime)](https://github.com/FoxRed-cmd/difftime/releases)

Android-приложение на Flutter: показывает текущее время в двух выбранных городах
России, Крыма, Севастополя, ДНР и ЛНР, знаковую разницу во времени и таблицу
пересчёта на сутки вперёд. Весь интерфейс русский, приложение работает офлайн:
справочник городов и база часовых поясов лежат внутри APK.

## Возможности

- Два слота городов: выбор из справочника с поиском по русскому названию,
  региону и альтернативным именам.
- Текущее время в обоих городах обновляется каждую секунду.
- Плашка разницы: «опережает на 2 ч», «отстаёт на 1 ч», «одинаковое время».
- Таблица пересчёта на 24 строки вперёд с подсветкой текущего часа.
- Выбранная пара городов запоминается между запусками.
- Экран «О приложении»: версии приложения и базы часовых поясов, атрибуция
  данных, лицензия.
- Никаких сетевых запросов и разрешений: всё считается локально.

## Установка

Готовый APK — в разделе [Releases](https://github.com/FoxRed-cmd/difftime/releases).
Нужен Android 7.0 (API 24) и новее. Установка через `adb`:

```bash
adb install -r time_shift-v0.0.1.apk
```

## Требования для разработки

- Flutter 3.47+ (Dart 3.13+).
- Android SDK: platform 36, build-tools 36.
- JDK 17+ (сборка проверена на JDK 25).
- Для установки: Android 7.0 (API 24) и новее, `adb` из platform-tools.

## Запуск и проверки

```bash
flutter pub get
flutter run                 # на подключённом устройстве или эмуляторе
flutter analyze
flutter test
```

## Сборка release APK

```bash
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk` (универсальный, все ABI,
около 50 MB). Установка на телефон:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Приложение не требует сети: при первом запуске ничего не скачивается, время
считается по базе часовых поясов из пакета `timezone`. Проверить офлайн-режим
можно в самолётном режиме или командами
`adb shell svc wifi disable && adb shell svc data disable`.

## CI и релизы

Конфигурация — `.github/workflows/ci.yml`.

- Пуш в `main` и pull request: `flutter analyze` и `flutter test` на
  Flutter 3.47.9 / JDK 25.
- Пуш тега `v*`: после успешных проверок CI собирает release APK, прикладывает
  его к workflow-артефактам и публикует GitHub Release с этим APK. Имя и
  `versionName` APK берутся из тега, `versionCode` — из номера запуска CI.

Выпустить новую версию:

```bash
# поднять version в pubspec.yaml, закоммитить, затем:
git tag v0.0.2
git push origin v0.0.2
```

Версия `0.0.1` — первый публичный релиз.

## Подпись

Release подписывается локальным keystore, который **не хранится в репозитории**:

- keystore: `~/.config/time_shift/time_shift.jks`;
- параметры: `android/key.properties` (в `.gitignore`, вместе с `*.jks` и
  `*.keystore`).

`android/app/build.gradle.kts` читает `android/key.properties`, если файл есть.
Если файла нет (чужой клон, CI без секретов), release собирается на debug-ключе,
чтобы сборка не падала; такой APK для раздачи не годится.

Создать новый keystore и файл параметров:

```bash
mkdir -p ~/.config/time_shift
keytool -genkeypair -v -storetype PKCS12 \
  -keystore ~/.config/time_shift/time_shift.jks \
  -alias time_shift -keyalg RSA -keysize 2048 -validity 10000
```

```properties
# android/key.properties
storePassword=<пароль>
keyPassword=<пароль>
keyAlias=time_shift
storeFile=/home/<user>/.config/time_shift/time_shift.jks
```

Проверить подпись собранного APK:

```bash
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

### Подпись в CI

Чтобы релизные APK из CI были подписаны тем же ключом, в настройках репозитория
(`Settings → Secrets and variables → Actions`) заданы секреты:

| Секрет | Значение |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 ~/.config/time_shift/time_shift.jks` |
| `ANDROID_STORE_PASSWORD` | пароль хранилища |
| `ANDROID_KEY_PASSWORD` | пароль ключа |
| `ANDROID_KEY_ALIAS` | `time_shift` |

Если секретов нет, CI соберёт APK на debug-ключе и предупредит об этом в логе.

## Иконка

Два циферблата с разным положением стрелок: legacy PNG в
`android/app/src/main/res/mipmap-*/ic_launcher.png` и adaptive icon
(`mipmap-anydpi-v26/ic_launcher.xml` + `drawable-*/ic_launcher_foreground.png`).
Иконки генерируются скриптом (нужен Pillow):

```bash
python3 tool/generate_icon.py
```

## Структура проекта

```
lib/
  main.dart              запуск: часовые пояса, справочник, сохранённый выбор
  app.dart               MaterialApp и тема
  domain/                город, состояние экрана, форматирование времени
  data/                  справочник городов, поиск, сохранение выбора
  ui/                    главный экран, слоты, поиск, плашка, таблица, «О приложении»
assets/cities.tsv        справочник городов (внутри APK)
tool/                    сборка справочника и генерация иконок
test/                    unit- и widget-тесты
```

## Данные

Справочник городов собран из дампов [GeoNames](https://www.geonames.org/)
(`cities1000`, `alternateNamesV2`), лицензия
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Данные модифицированы:
отфильтрован срез регионов, добавлены русские названия, часовой пояс для ДНР и
ЛНР переопределён на `Europe/Moscow`. Скрипт сборки справочника —
`tool/build_cities_asset.py`. Атрибуция также показана в приложении на экране
«О приложении».

## Документация для агентов

- `AGENTS.md` — правила работы в репозитории.
- `GLOSSARY.md` — словарь домена.
- `docs/adr/` — архитектурные решения.
- `.scratch/<feature>/` — локальные спеки и тикеты.

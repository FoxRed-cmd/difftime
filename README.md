# Разница времени

Android-приложение на Flutter: показывает текущее время в двух выбранных городах
России, Крыма, Севастополя, ДНР и ЛНР, знаковую разницу во времени и таблицу
пересчёта на сутки вперёд. Весь интерфейс русский, приложение работает офлайн:
справочник городов и база часовых поясов лежат внутри APK.

## Требования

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

## Подпись

Release подписывается локальным keystore, который **не хранится в репозитории**:

- keystore: `~/.config/time_shift/time_shift.jks`;
- параметры: `android/key.properties` (в `.gitignore`, вместе с `*.jks` и
  `*.keystore`).

`android/app/build.gradle.kts` читает `android/key.properties`, если файл есть.
Если файла нет (чужой клон, CI), release собирается на debug-ключе, чтобы
сборка не падала; такой APK для раздачи не годится.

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

## Иконка

Два циферблата с разным положением стрелок: legacy PNG в
`android/app/src/main/res/mipmap-*/ic_launcher.png` и adaptive icon
(`mipmap-anydpi-v26/ic_launcher.xml` + `drawable-*/ic_launcher_foreground.png`).
Иконки генерируются скриптом (нужен Pillow):

```bash
python3 tool/generate_icon.py
```

## Данные

Справочник городов собран из дампов [GeoNames](https://www.geonames.org/)
(`cities1000`, `alternateNamesV2`), лицензия
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Данные модифицированы:
отфильтрован срез регионов, добавлены русские названия, часовой пояс для ДНР и
ЛНР переопределён на `Europe/Moscow`. Скрипт сборки справочника —
`tool/build_cities_asset.py`. Атрибуция также показана в приложении на экране
«О приложении».

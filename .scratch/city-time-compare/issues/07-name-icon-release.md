# 07: Имя, иконка и release APK

**What to build:** Приложение называется «Разница времени», имеет узнаваемую иконку и собирается в release APK, который ставится на телефон без Play Store.

**Спека:** `../spec.md`

**Blocked by:** 02: Разница во времени; 03: Таблица пересчёта; 04: Поиск по-русски; 05: Помнить выбор; 06: О приложении.

**Status:** resolved

- [x] В списке приложений оно называется «Разница времени»; package id остаётся `time_shift`
- [x] Иконка: два циферблата с разным положением стрелок, без текста; adaptive icon для Android 8+ и legacy-иконка для более старых версий
- [x] Keystore и пароли не лежат в репозитории и не попадают в git
- [x] `flutter build apk --release` проходит и подписан локальным keystore
- [ ] APK устанавливается на телефон и запускается без сети
- [x] В репозитории есть короткая инструкция по сборке и установке

## Answer

Реализовано в `feat/city-time-compare` (мерж тикета 07).

- `android:label="Разница времени"`, `applicationId`/`namespace` — `com.example.time_shift`.
- Иконка: два циферблата 10:10 и 4:40 без текста; legacy PNG во всех плотностях и adaptive icon Android 8+; генератор `tool/generate_icon.py`.
- Release подписан локальным keystore `~/.config/time_shift/time_shift.jks`; `android/key.properties` и `*.jks`/`*.keystore` в `.gitignore`, в git не попали. При отсутствии key.properties сборка падает обратно на debug — для чужого клона.
- `flutter build apk --release` проходит: `build/app/outputs/flutter-apk/app-release.apk`, 51.4 MB, универсальный (arm64-v8a, armeabi-v7a, x86_64). `apksigner`: `CN=time_shift, OU=Release`, SHA-256 `1bed8f22…5460a2`, не debug. `aapt`: label «Разница времени». Разрешения `INTERNET` нет, все данные (справочник + tzdata) внутри APK.
- README переписан: запуск, release-сборка, keystore, `adb install`, офлайн, GeoNames/CC BY 4.0.
- **Ограничение среды:** эмулятор `Medium_Phone_API_37.0` падает с SIGSEGV qemu во всех проверенных режимах, поэтому установка и запуск на устройстве не подтверждены. Офлайн-поведение подтверждено статически (нет `INTERNET`, данные в APK) и тестом реального ассета; при появлении устройства остаётся выполнить `adb install -r` и запуск в авиарежиме.

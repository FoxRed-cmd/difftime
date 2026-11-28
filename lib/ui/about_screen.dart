import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Версия базы часовых поясов, поставляемой с приложением (`timezone` 0.11.2).
///
/// Значение фиксируется при сборке: при обновлении зависимости его нужно
/// сверить с базой и поправить здесь.
const timeZoneDatabaseVersion = '2026e';

/// Справочник GeoNames — источник данных о городах.
const geoNamesUrl = 'https://www.geonames.org/';

/// Лицензия Creative Commons Attribution 4.0.
const geoNamesLicenseUrl = 'https://creativecommons.org/licenses/by/4.0/';

/// Открывает ссылку во внешнем браузере.
Future<bool> openExternalLink(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Экран «О приложении»: версии приложения и базы поясов, атрибуция данных.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.appVersion, this.launchLink});

  /// Версия приложения. В тестах подставляется, чтобы не трогать каналы
  /// платформы; в приложении не задаётся и читается из пакета.
  final String? appVersion;

  /// Открытие ссылки. В тестах подменяется, по умолчанию — внешний браузер.
  final Future<bool> Function(Uri uri)? launchLink;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _version = widget.appVersion;
    if (_version == null) {
      _loadVersion();
    }
  }

  Future<void> _loadVersion() async {
    String version;
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } on Exception {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _version = version);
  }

  Future<void> _open(String url) async {
    final launcher = widget.launchLink ?? openExternalLink;
    await launcher(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Разница времени', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Время в двух городах России, разница между ними '
              'и таблица пересчёта на сутки.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Версия приложения ${_version ?? '…'}',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'База часовых поясов: $timeZoneDatabaseVersion',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(
              'Данные о городах: GeoNames, CC BY 4.0',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '© GeoNames.org, 2026',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            _LinkButton(
              label: 'GeoNames.org',
              onPressed: () => _open(geoNamesUrl),
            ),
            _LinkButton(
              label: 'CC BY 4.0',
              onPressed: () => _open(geoNamesLicenseUrl),
            ),
            const SizedBox(height: 8),
            Text(
              'Данные модифицированы: отобрана подвыборка городов России, '
              'Крыма, Севастополя, ДНР и ЛНР, добавлены русские названия.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ссылка, нажимаемая целиком, с подчёркиванием и цветом акцента.
class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: color,
        ),
        child: Text(
          label,
          style: TextStyle(color: color, decoration: TextDecoration.underline),
        ),
      ),
    );
  }
}

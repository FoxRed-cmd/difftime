import 'dart:async';

import 'package:flutter/material.dart';

import '../data/city_repository.dart';
import '../data/selection_store.dart';
import '../domain/city.dart';
import '../domain/screen_state.dart';
import 'about_screen.dart';
import 'city_field.dart';
import 'city_search_sheet.dart';
import 'conversion_table.dart';
import 'difference_banner.dart';

/// Поле главного экрана, в котором выбирается город.
enum CitySlot {
  first('Первый город'),
  second('Второй город');

  const CitySlot(this.label);

  /// Подпись поля: «Первый город» или «Второй город».
  final String label;
}

/// Пункт меню главного экрана.
enum _MenuAction { about }

/// Главный экран: два поля выбора города и текущее время в них.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    this.initialFirst,
    this.initialSecond,
    this.clock,
    this.store,
    this.aboutScreenBuilder,
  });

  final CityRepository repository;

  /// Хранилище выбора; `null` — выбор не запоминается (например, в тестах).
  final SelectionStore? store;

  /// Город верхнего поля при открытии экрана.
  final City? initialFirst;

  /// Город нижнего поля при открытии экрана.
  final City? initialSecond;

  /// Источник текущего момента; в тестах подставляется фиксированное время.
  final DateTime Function()? clock;

  /// Сборка экрана «О приложении»; в тестах подставляется с готовой версией,
  /// чтобы не обращаться к каналам платформы.
  final WidgetBuilder? aboutScreenBuilder;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late City? _first = widget.initialFirst;
  late City? _second = widget.initialSecond;
  late DateTime _now = _readClock();
  Timer? _timer;

  DateTime _readClock() => (widget.clock ?? DateTime.now)();

  City? _cityIn(CitySlot slot) => switch (slot) {
    CitySlot.first => _first,
    CitySlot.second => _second,
  };

  void _setCity(CitySlot slot, City? city) {
    switch (slot) {
      case CitySlot.first:
        _first = city;
      case CitySlot.second:
        _second = city;
    }
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = _readClock());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _selectCity(CitySlot slot) async {
    final selected = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CitySearchSheet(
        cities: widget.repository.all,
        clock: () => _now,
        title: slot.label,
      ),
    );
    if (selected == null || !mounted) {
      return;
    }
    setState(() => _setCity(slot, selected));
    await _saveSelection();
  }

  Future<void> _clearCity(CitySlot slot) async {
    setState(() => _setCity(slot, null));
    await _saveSelection();
  }

  /// Запоминает текущую пару идентификаторов без отдельной кнопки.
  Future<void> _saveSelection() async {
    await widget.store?.save(
      SelectedCityIds(first: _first?.id, second: _second?.id),
    );
  }

  void _openAbout() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: widget.aboutScreenBuilder ?? (context) => const AboutScreen(),
      ),
    );
  }

  /// Поле слота [slot] со временем [moment]; `null` — город не выбран.
  Widget _buildCityField(CitySlot slot, CityMoment? moment) {
    return CityField(
      label: slot.label,
      moment: moment,
      onTap: () => unawaited(_selectCity(slot)),
      onClear: () => unawaited(_clearCity(slot)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = _cityIn(CitySlot.first);
    final second = _cityIn(CitySlot.second);
    final screenState = first != null && second != null
        ? buildScreenState(first: first, second: second, now: _now)
        : null;
    final firstMoment =
        screenState?.first ??
        (first == null ? null : cityMomentAt(first, _now));
    final secondMoment =
        screenState?.second ??
        (second == null ? null : cityMomentAt(second, _now));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Разница времени'),
        actions: [
          PopupMenuButton<_MenuAction>(
            tooltip: 'Меню',
            onSelected: (action) {
              switch (action) {
                case _MenuAction.about:
                  _openAbout();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _MenuAction.about,
                child: Text('О приложении'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildCityField(CitySlot.first, firstMoment),
            const SizedBox(height: 12),
            _buildCityField(CitySlot.second, secondMoment),
            const SizedBox(height: 24),
            if (screenState == null || first == null || second == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Выберите два города',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else ...[
              DifferenceBanner(state: screenState),
              const SizedBox(height: 16),
              ConversionTable(
                rows: screenState.rows,
                firstCityName: first.name,
                secondCityName: second.name,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

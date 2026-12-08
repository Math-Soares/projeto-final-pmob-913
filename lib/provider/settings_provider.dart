import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDark = false;
  String _unidade = '°C';

  bool get isDark => _isDark;
  String get unidade => _unidade;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('DarkTheme') ?? false;
    _unidade = prefs.getString('TempUnit') ?? '°C';
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('DarkTheme', value);
  }

  Future<void> setUnidade(String value) async {
    _unidade = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('TempUnit', value);
  }

  // A API entrega em Celsius; a conversão é feita só na exibição
  String formatar(num celsius) => _unidade == '°F'
      ? '${(celsius * 9 / 5 + 32).round()}°F'
      : '${celsius.round()}°C';
}
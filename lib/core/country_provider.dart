import 'package:flutter/material.dart';
import 'services/country_service.dart';
import 'session_manager.dart';
import 'helpers/country_helper.dart';

class CountryProvider extends ChangeNotifier {
  final SessionManager _manager;
  CountryProvider(this._manager);

  String _countryCode = 'TN';
  String get countryCode => _countryCode;
  String get countryName => CountryHelper.getCountry(_countryCode, _manager.localeCode ?? 'fr').name;
  String get flag => CountryHelper.getFlagEmoji(_countryCode);

  CountryService get service => CountryService(_manager.localeCode ?? 'fr');

  Future<void> load() async {
    final saved = _manager.countryCode;
    if (saved != null) {
      _countryCode = saved;
      notifyListeners();
    }
  }

  Future<void> setCountry(String code) async {
    if (_countryCode == code) return;
    _countryCode = code;
    notifyListeners();
    await _manager.setCountryCode(code);
  }
}

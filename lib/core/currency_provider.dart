import 'package:flutter/material.dart';
import 'session_manager.dart';

/// Provider qui gère la devise sélectionnée par l'utilisateur.
/// Persiste le choix via SessionManager et notifie les widgets lors du changement.
class CurrencyProvider extends ChangeNotifier {
  final SessionManager _manager;
  CurrencyProvider(this._manager);

  String _code = 'TND';
  String get code => _code;

  String get symbol => _symbols[_code] ?? _code;

  String get label => labels[_code] ?? '$_code (${_symbols[_code] ?? _code})';

  static const Map<String, String> _symbols = {
  // Note: utiliser r'$' pour tous les symboles dollar
    'AED': 'د.إ',
    'AFN': '؋',
    'ALL': 'L',
    'AMD': '֏',
    'ANG': 'ƒ',
    'AOA': 'Kz',
    'ARS': r'$',
    'AUD': r'$',
    'AWG': 'ƒ',
    'AZN': '₼',
    'BAM': 'KM',
    'BBD': r'$',
    'BDT': '৳',
    'BGN': 'лв',
    'BHD': '.د.ب',
    'BIF': 'FBu',
    'BMD': r'$',
    'BND': r'$',
    'BOB': 'Bs.',
    'BRL': r'$',
    'BSD': r'$',
    'BTN': 'Nu.',
    'BWP': 'P',
    'BYN': 'Br',
    'BZD': r'BZ$',
    'CAD': r'$',
    'CDF': 'FC',
    'CHF': 'CHF',
    'CLP': r'$',
    'CNY': '¥',
    'COP': r'$',
    'CRC': '₡',
    'CUP': '₱',
    'CVE': r'$',
    'CZK': 'Kč',
    'DJF': 'Fdj',
    'DKK': 'kr',
    'DOP': r'RD$',
    'DZD': 'د.ج',
    'EGP': '£',
    'ERN': 'Nfk',
    'ETB': 'Br',
    'EUR': '€',
    'FJD': r'$',
    'FKP': '£',
    'GBP': '£',
    'GEL': '₾',
    'GGP': '£',
    'GHS': '₵',
    'GIP': '£',
    'GMD': 'D',
    'GNF': 'FG',
    'GTQ': 'Q',
    'GYD': r'$',
    'HKD': r'$',
    'HNL': 'L',
    'HRK': 'kn',
    'HTG': 'G',
    'HUF': 'Ft',
    'IDR': 'Rp',
    'ILS': '₪',
    'IMP': '£',
    'INR': '₹',
    'IQD': 'ع.د',
    'IRR': '﷼',
    'ISK': 'kr',
    'JEP': '£',
    'JMD': r'J$',
    'JOD': 'د.ا',
    'JPY': '¥',
    'KES': 'KSh',
    'KGS': 'с',
    'KHR': '៛',
    'KMF': 'CF',
    'KPW': '₩',
    'KRW': '₩',
    'KWD': 'د.ك',
    'KYD': r'$',
    'KZT': '₸',
    'LAK': '₭',
    'LBP': 'ل.ل',
    'LKR': 'Rs',
    'LRD': r'$',
    'LSL': 'L',
    'LYD': 'ل.د',
    'MAD': 'د.م.',
    'MDL': 'L',
    'MGA': 'Ar',
    'MKD': 'ден',
    'MMK': 'Ks',
    'MNT': '₮',
    'MOP': 'P',
    'MRU': 'UM',
    'MUR': '₨',
    'MVR': '.ރ',
    'MWK': 'MK',
    'MXN': r'$',
    'MYR': 'RM',
    'MZN': 'MT',
    'NAD': r'$',
    'NGN': '₦',
    'NIO': r'C$',
    'NOK': 'kr',
    'NPR': '₨',
    'NZD': r'$',
    'OMR': '﷼',
    'PAB': 'B/.',
    'PEN': 'S/',
    'PGK': 'K',
    'PHP': '₱',
    'PKR': '₨',
    'PLN': 'zł',
    'PYG': '₲',
    'QAR': '﷼',
    'RON': 'lei',
    'RSD': 'дин.',
    'RUB': '₽',
    'RWF': 'FRw',
    'SAR': '﷼',
    'SBD': r'$',
    'SCR': '₨',
    'SDG': 'ج.س.',
    'SEK': 'kr',
    'SGD': r'$',
    'SHP': '£',
    'SLE': 'Le',
    'SOS': 'Sh',
    'SRD': r'$',
    'SSP': '£',
    'STN': 'Db',
    'SVC': r'$',
    'SYP': '£',
    'SZL': 'L',
    'THB': '฿',
    'TJS': 'ЅМ',
    'TMT': 'm',
    'TND': 'DT',
    'TOP': r'T$',
    'TRY': '₺',
    'TTD': r'TT$',
    'TWD': r'NT$',
    'TZS': 'Sh',
    'UAH': '₴',
    'UGX': 'USh',
    'USD': r'$',
    'UYU': r'$',
    'UZS': "so'm",
    'VES': 'Bs.',
    'VND': '₫',
    'VUV': 'VT',
    'WST': 'T',
    'XAF': 'FCFA',
    'XCD': r'$',
    'XOF': 'CFA',
    'XPF': '₣',
    'YER': '﷼',
    'ZAR': 'R',
    'ZMW': 'ZK',
    'ZWL': r'$',
  };

  static Map<String, String> get labels => _labels;
  static final Map<String, String> _labels = () {
    final m = <String, String>{
      'EUR': 'Euro (EUR)',
      'TND': 'Dinar tunisien (TND)',
      'USD': 'US Dollar (USD)',
    };
    for (final code in _symbols.keys) {
      m.putIfAbsent(code, () => code);
    }
    return m;
  }();

  static List<String> get codes => _symbols.keys.toList();

  Future<void> load() async {
    final saved = _manager.currencyCode;
    if (saved != null && codes.contains(saved)) {
      _code = saved;
      notifyListeners();
    }
  }

  Future<void> setCode(String code) async {
    if (!codes.contains(code) || _code == code) return;
    _code = code;
    notifyListeners();
    await _manager.setCurrencyCode(code);
  }
}

import '../../data/models/country_model.dart';
import '../../data/models/currency_model.dart';
import '../data/countries.dart';

class CountryHelper {
  CountryHelper._();

  static final Map<String, String> _flagCache = {};

  static String getFlagEmoji(String countryCode) {
    if (_flagCache.containsKey(countryCode)) return _flagCache[countryCode]!;
    final codeUnits = countryCode.toUpperCase().codeUnits.map((c) => c - 0x41 + 0x1F1E6);
    final flag = String.fromCharCodes(codeUnits);
    _flagCache[countryCode] = flag;
    return flag;
  }

  static String localizedName(String countryCode, String langCode) {
    final entry = _namesByCode[countryCode.toUpperCase()];
    if (entry == null) return countryCode;
    return entry[langCode] ?? entry['en'] ?? countryCode;
  }

  static CountryModel getCountry(String code, String langCode) {
    final entry = CountryData.byRawCode(code);
    if (entry == null) {
      return CountryModel(code: code, name: code, currencyCode: '', phoneCode: '');
    }
    return CountryModel(
      code: entry.code,
      name: localizedName(entry.code, langCode),
      currencyCode: entry.currencyCode,
      phoneCode: entry.phoneCode,
    );
  }

  static List<CountryModel> allCountries(String langCode) => CountryData.all.map((e) {
        final name = localizedName(e.code, langCode);
        return CountryModel(code: e.code, name: name, currencyCode: e.currencyCode, phoneCode: e.phoneCode);
      }).toList();

  static List<CountryModel> search(String query, String langCode) {
    final q = query.toLowerCase();
    return allCountries(langCode).where((c) => c.name.toLowerCase().contains(q) || c.code.toLowerCase().contains(q)).toList();
  }
}

class CurrencyHelper {
  CurrencyHelper._();

  static final Map<String, CurrencyModel> _cache = {};

  static CurrencyModel? byCode(String code) {
    if (_cache.containsKey(code)) return _cache[code];
    final symbol = _symbolMap[code];
    if (symbol == null) return null;
    final currency = CurrencyModel(code: code, name: code, symbol: symbol);
    _cache[code] = currency;
    return currency;
  }

  static String symbol(String code) => _symbolMap[code] ?? code;

  static List<CurrencyModel> get all => _allCurrencies;
  static final List<CurrencyModel> _allCurrencies = _symbolMap.entries
      .map((e) => CurrencyModel(code: e.key, name: e.key, symbol: e.value))
      .toList()
    ..sort((a, b) => a.code.compareTo(b.code));

  static List<CurrencyModel> search(String query) {
    final q = query.toLowerCase();
    return all.where((c) => c.code.toLowerCase().contains(q)).toList();
  }

  static const Map<String, String> _symbolMap = {
    'AED': 'د.إ', 'AFN': '؋', 'ALL': 'L', 'AMD': '֏',
    'ANG': 'ƒ', 'AOA': 'Kz', 'ARS': r'$', 'AUD': r'$',
    'AWG': 'ƒ', 'AZN': '₼', 'BAM': 'KM', 'BBD': r'$',
    'BDT': '৳', 'BGN': 'лв', 'BHD': '.د.ب', 'BIF': 'FBu',
    'BMD': r'$', 'BND': r'$', 'BOB': 'Bs.', 'BRL': r'$',
    'BSD': r'$', 'BTN': 'Nu.', 'BWP': 'P', 'BYN': 'Br',
    'BZD': r'BZ$', 'CAD': r'$', 'CDF': 'FC', 'CHF': 'CHF',
    'CLP': r'$', 'CNY': '¥', 'COP': r'$', 'CRC': '₡',
    'CUP': '₱', 'CVE': r'$', 'CZK': 'Kč', 'DJF': 'Fdj',
    'DKK': 'kr', 'DOP': r'RD$', 'DZD': 'د.ج', 'EGP': '£',
    'ERN': 'Nfk', 'ETB': 'Br', 'EUR': '€', 'FJD': r'$',
    'FKP': '£', 'GBP': '£', 'GEL': '₾', 'GGP': '£',
    'GHS': '₵', 'GIP': '£', 'GMD': 'D', 'GNF': 'FG',
    'GTQ': 'Q', 'GYD': r'$', 'HKD': r'$', 'HNL': 'L',
    'HRK': 'kn', 'HTG': 'G', 'HUF': 'Ft', 'IDR': 'Rp',
    'ILS': '₪', 'IMP': '£', 'INR': '₹', 'IQD': 'ع.د',
    'IRR': '﷼', 'ISK': 'kr', 'JEP': '£', 'JMD': r'J$',
    'JOD': 'د.ا', 'JPY': '¥', 'KES': 'KSh', 'KGS': 'с',
    'KHR': '៛', 'KMF': 'CF', 'KPW': '₩', 'KRW': '₩',
    'KWD': 'د.ك', 'KYD': r'$', 'KZT': '₸', 'LAK': '₭',
    'LBP': 'ل.ل', 'LKR': 'Rs', 'LRD': r'$', 'LSL': 'L',
    'LYD': 'ل.د', 'MAD': 'د.م.', 'MDL': 'L', 'MGA': 'Ar',
    'MKD': 'ден', 'MMK': 'Ks', 'MNT': '₮', 'MOP': 'P',
    'MRU': 'UM', 'MUR': '₨', 'MVR': '.ރ', 'MWK': 'MK',
    'MXN': r'$', 'MYR': 'RM', 'MZN': 'MT', 'NAD': r'$',
    'NGN': '₦', 'NIO': r'C$', 'NOK': 'kr', 'NPR': '₨',
    'NZD': r'$', 'OMR': '﷼', 'PAB': 'B/.', 'PEN': 'S/',
    'PGK': 'K', 'PHP': '₱', 'PKR': '₨', 'PLN': 'zł',
    'PYG': '₲', 'QAR': '﷼', 'RON': 'lei', 'RSD': 'дин.',
    'RUB': '₽', 'RWF': 'FRw', 'SAR': '﷼', 'SBD': r'$',
    'SCR': '₨', 'SDG': 'ج.س.', 'SEK': 'kr', 'SGD': r'$',
    'SHP': '£', 'SLE': 'Le', 'SOS': 'Sh', 'SRD': r'$',
    'SSP': '£', 'STN': 'Db', 'SVC': r'$', 'SYP': '£',
    'SZL': 'L', 'THB': '฿', 'TJS': 'ЅМ', 'TMT': 'm',
    'TND': 'DT', 'TOP': r'T$', 'TRY': '₺', 'TTD': r'TT$',
    'TWD': r'NT$', 'TZS': 'Sh', 'UAH': '₴', 'UGX': 'USh',
    'USD': r'$', 'UYU': r'$', 'UZS': "so'm", 'VES': 'Bs.',
    'VND': '₫', 'VUV': 'VT', 'WST': 'T', 'XAF': 'FCFA',
    'XCD': r'$', 'XOF': 'CFA', 'XPF': '₣', 'YER': '﷼',
    'ZAR': 'R', 'ZMW': 'ZK', 'ZWL': r'$',
  };
}

final Map<String, Map<String, String>> _namesByCode = () {
  final m = <String, Map<String, String>>{};
  for (final entry in _countryNames) {
    m[entry.code] = entry.names;
  }
  return m;
}();

const _countryNames = <_CountryNames>[
  _CountryNames('AF', {'en': 'Afghanistan', 'fr': 'Afghanistan', 'ar': 'أفغانستان'}),
  _CountryNames('AL', {'en': 'Albania', 'fr': 'Albanie', 'ar': 'ألبانيا'}),
  _CountryNames('DZ', {'en': 'Algeria', 'fr': 'Algérie', 'ar': 'الجزائر'}),
  _CountryNames('AD', {'en': 'Andorra', 'fr': 'Andorre', 'ar': 'أندورا'}),
  _CountryNames('AO', {'en': 'Angola', 'fr': 'Angola', 'ar': 'أنغولا'}),
  _CountryNames('AG', {'en': 'Antigua and Barbuda', 'fr': 'Antigua-et-Barbuda', 'ar': 'أنتيغوا وبربودا'}),
  _CountryNames('AR', {'en': 'Argentina', 'fr': 'Argentine', 'ar': 'الأرجنتين'}),
  _CountryNames('AM', {'en': 'Armenia', 'fr': 'Arménie', 'ar': 'أرمينيا'}),
  _CountryNames('AU', {'en': 'Australia', 'fr': 'Australie', 'ar': 'أستراليا'}),
  _CountryNames('AT', {'en': 'Austria', 'fr': 'Autriche', 'ar': 'النمسا'}),
  _CountryNames('AZ', {'en': 'Azerbaijan', 'fr': 'Azerbaïdjan', 'ar': 'أذربيجان'}),
  _CountryNames('BS', {'en': 'Bahamas', 'fr': 'Bahamas', 'ar': 'الباهاما'}),
  _CountryNames('BH', {'en': 'Bahrain', 'fr': 'Bahreïn', 'ar': 'البحرين'}),
  _CountryNames('BD', {'en': 'Bangladesh', 'fr': 'Bangladesh', 'ar': 'بنغلاديش'}),
  _CountryNames('BB', {'en': 'Barbados', 'fr': 'Barbade', 'ar': 'بربادوس'}),
  _CountryNames('BY', {'en': 'Belarus', 'fr': 'Biélorussie', 'ar': 'بيلاروسيا'}),
  _CountryNames('BE', {'en': 'Belgium', 'fr': 'Belgique', 'ar': 'بلجيكا'}),
  _CountryNames('BZ', {'en': 'Belize', 'fr': 'Belize', 'ar': 'بليز'}),
  _CountryNames('BJ', {'en': 'Benin', 'fr': 'Bénin', 'ar': 'بنين'}),
  _CountryNames('BT', {'en': 'Bhutan', 'fr': 'Bhoutan', 'ar': 'بوتان'}),
  _CountryNames('BO', {'en': 'Bolivia', 'fr': 'Bolivie', 'ar': 'بوليفيا'}),
  _CountryNames('BA', {'en': 'Bosnia and Herzegovina', 'fr': 'Bosnie-Herzégovine', 'ar': 'البوسنة والهرسك'}),
  _CountryNames('BW', {'en': 'Botswana', 'fr': 'Botswana', 'ar': 'بوتسوانا'}),
  _CountryNames('BR', {'en': 'Brazil', 'fr': 'Brésil', 'ar': 'البرازيل'}),
  _CountryNames('BN', {'en': 'Brunei', 'fr': 'Brunei', 'ar': 'بروناي'}),
  _CountryNames('BG', {'en': 'Bulgaria', 'fr': 'Bulgarie', 'ar': 'بلغاريا'}),
  _CountryNames('BF', {'en': 'Burkina Faso', 'fr': 'Burkina Faso', 'ar': 'بوركينا فاسو'}),
  _CountryNames('BI', {'en': 'Burundi', 'fr': 'Burundi', 'ar': 'بوروندي'}),
  _CountryNames('CV', {'en': 'Cabo Verde', 'fr': 'Cap-Vert', 'ar': 'الرأس الأخضر'}),
  _CountryNames('KH', {'en': 'Cambodia', 'fr': 'Cambodge', 'ar': 'كمبوديا'}),
  _CountryNames('CM', {'en': 'Cameroon', 'fr': 'Cameroun', 'ar': 'الكاميرون'}),
  _CountryNames('CA', {'en': 'Canada', 'fr': 'Canada', 'ar': 'كندا'}),
  _CountryNames('CF', {'en': 'Central African Republic', 'fr': 'République centrafricaine', 'ar': 'جمهورية أفريقيا الوسطى'}),
  _CountryNames('TD', {'en': 'Chad', 'fr': 'Tchad', 'ar': 'تشاد'}),
  _CountryNames('CL', {'en': 'Chile', 'fr': 'Chili', 'ar': 'تشيلي'}),
  _CountryNames('CN', {'en': 'China', 'fr': 'Chine', 'ar': 'الصين'}),
  _CountryNames('CO', {'en': 'Colombia', 'fr': 'Colombie', 'ar': 'كولومبيا'}),
  _CountryNames('KM', {'en': 'Comoros', 'fr': 'Comores', 'ar': 'جزر القمر'}),
  _CountryNames('CD', {'en': 'Congo (DRC)', 'fr': 'Congo (RDC)', 'ar': 'الكونغو (جمهورية الكونغو الديمقراطية)'}),
  _CountryNames('CG', {'en': 'Congo (Republic)', 'fr': 'Congo (République)', 'ar': 'الكونغو (جمهورية)'}),
  _CountryNames('CR', {'en': 'Costa Rica', 'fr': 'Costa Rica', 'ar': 'كوستاريكا'}),
  _CountryNames('HR', {'en': 'Croatia', 'fr': 'Croatie', 'ar': 'كرواتيا'}),
  _CountryNames('CU', {'en': 'Cuba', 'fr': 'Cuba', 'ar': 'كوبا'}),
  _CountryNames('CY', {'en': 'Cyprus', 'fr': 'Chypre', 'ar': 'قبرص'}),
  _CountryNames('CZ', {'en': 'Czech Republic', 'fr': 'République tchèque', 'ar': 'جمهورية التشيك'}),
  _CountryNames('DK', {'en': 'Denmark', 'fr': 'Danemark', 'ar': 'الدنمارك'}),
  _CountryNames('DJ', {'en': 'Djibouti', 'fr': 'Djibouti', 'ar': 'جيبوتي'}),
  _CountryNames('DM', {'en': 'Dominica', 'fr': 'Dominique', 'ar': 'دومينيكا'}),
  _CountryNames('DO', {'en': 'Dominican Republic', 'fr': 'République dominicaine', 'ar': 'جمهورية الدومينيكان'}),
  _CountryNames('EC', {'en': 'Ecuador', 'fr': 'Équateur', 'ar': 'الإكوادور'}),
  _CountryNames('EG', {'en': 'Egypt', 'fr': 'Égypte', 'ar': 'مصر'}),
  _CountryNames('SV', {'en': 'El Salvador', 'fr': 'Salvador', 'ar': 'السلفادور'}),
  _CountryNames('GQ', {'en': 'Equatorial Guinea', 'fr': 'Guinée équatoriale', 'ar': 'غينيا الاستوائية'}),
  _CountryNames('ER', {'en': 'Eritrea', 'fr': 'Érythrée', 'ar': 'إريتريا'}),
  _CountryNames('EE', {'en': 'Estonia', 'fr': 'Estonie', 'ar': 'إستونيا'}),
  _CountryNames('SZ', {'en': 'Eswatini', 'fr': 'Eswatini', 'ar': 'إسواتيني'}),
  _CountryNames('ET', {'en': 'Ethiopia', 'fr': 'Éthiopie', 'ar': 'إثيوبيا'}),
  _CountryNames('FJ', {'en': 'Fiji', 'fr': 'Fidji', 'ar': 'فيجي'}),
  _CountryNames('FI', {'en': 'Finland', 'fr': 'Finlande', 'ar': 'فنلندا'}),
  _CountryNames('FR', {'en': 'France', 'fr': 'France', 'ar': 'فرنسا'}),
  _CountryNames('GA', {'en': 'Gabon', 'fr': 'Gabon', 'ar': 'الغابون'}),
  _CountryNames('GM', {'en': 'Gambia', 'fr': 'Gambie', 'ar': 'غامبيا'}),
  _CountryNames('GE', {'en': 'Georgia', 'fr': 'Géorgie', 'ar': 'جورجيا'}),
  _CountryNames('DE', {'en': 'Germany', 'fr': 'Allemagne', 'ar': 'ألمانيا'}),
  _CountryNames('GH', {'en': 'Ghana', 'fr': 'Ghana', 'ar': 'غانا'}),
  _CountryNames('GR', {'en': 'Greece', 'fr': 'Grèce', 'ar': 'اليونان'}),
  _CountryNames('GD', {'en': 'Grenada', 'fr': 'Grenade', 'ar': 'غرينادا'}),
  _CountryNames('GT', {'en': 'Guatemala', 'fr': 'Guatemala', 'ar': 'غواتيمالا'}),
  _CountryNames('GN', {'en': 'Guinea', 'fr': 'Guinée', 'ar': 'غينيا'}),
  _CountryNames('GW', {'en': 'Guinea-Bissau', 'fr': 'Guinée-Bissau', 'ar': 'غينيا بيساو'}),
  _CountryNames('GY', {'en': 'Guyana', 'fr': 'Guyana', 'ar': 'غيانا'}),
  _CountryNames('HT', {'en': 'Haiti', 'fr': 'Haïti', 'ar': 'هايتي'}),
  _CountryNames('HN', {'en': 'Honduras', 'fr': 'Honduras', 'ar': 'هندوراس'}),
  _CountryNames('HK', {'en': 'Hong Kong', 'fr': 'Hong Kong', 'ar': 'هونغ كونغ'}),
  _CountryNames('HU', {'en': 'Hungary', 'fr': 'Hongrie', 'ar': 'المجر'}),
  _CountryNames('IS', {'en': 'Iceland', 'fr': 'Islande', 'ar': 'آيسلندا'}),
  _CountryNames('IN', {'en': 'India', 'fr': 'Inde', 'ar': 'الهند'}),
  _CountryNames('ID', {'en': 'Indonesia', 'fr': 'Indonésie', 'ar': 'إندونيسيا'}),
  _CountryNames('IR', {'en': 'Iran', 'fr': 'Iran', 'ar': 'إيران'}),
  _CountryNames('IQ', {'en': 'Iraq', 'fr': 'Irak', 'ar': 'العراق'}),
  _CountryNames('IE', {'en': 'Ireland', 'fr': 'Irlande', 'ar': 'أيرلندا'}),
  _CountryNames('IL', {'en': 'Israel', 'fr': 'Israël', 'ar': 'إسرائيل'}),
  _CountryNames('IT', {'en': 'Italy', 'fr': 'Italie', 'ar': 'إيطاليا'}),
  _CountryNames('CI', {'en': 'Ivory Coast', 'fr': "Côte d'Ivoire", 'ar': 'ساحل العاج'}),
  _CountryNames('JM', {'en': 'Jamaica', 'fr': 'Jamaïque', 'ar': 'جامايكا'}),
  _CountryNames('JP', {'en': 'Japan', 'fr': 'Japon', 'ar': 'اليابان'}),
  _CountryNames('JO', {'en': 'Jordan', 'fr': 'Jordanie', 'ar': 'الأردن'}),
  _CountryNames('KZ', {'en': 'Kazakhstan', 'fr': 'Kazakhstan', 'ar': 'كازاخستان'}),
  _CountryNames('KE', {'en': 'Kenya', 'fr': 'Kenya', 'ar': 'كينيا'}),
  _CountryNames('KI', {'en': 'Kiribati', 'fr': 'Kiribati', 'ar': 'كيريباتي'}),
  _CountryNames('KP', {'en': 'North Korea', 'fr': 'Corée du Nord', 'ar': 'كوريا الشمالية'}),
  _CountryNames('KR', {'en': 'South Korea', 'fr': 'Corée du Sud', 'ar': 'كوريا الجنوبية'}),
  _CountryNames('KW', {'en': 'Kuwait', 'fr': 'Koweït', 'ar': 'الكويت'}),
  _CountryNames('KG', {'en': 'Kyrgyzstan', 'fr': 'Kirghizistan', 'ar': 'قيرغيزستان'}),
  _CountryNames('LA', {'en': 'Laos', 'fr': 'Laos', 'ar': 'لاوس'}),
  _CountryNames('LV', {'en': 'Latvia', 'fr': 'Lettonie', 'ar': 'لاتفيا'}),
  _CountryNames('LB', {'en': 'Lebanon', 'fr': 'Liban', 'ar': 'لبنان'}),
  _CountryNames('LS', {'en': 'Lesotho', 'fr': 'Lesotho', 'ar': 'ليسوتو'}),
  _CountryNames('LR', {'en': 'Liberia', 'fr': 'Libéria', 'ar': 'ليبيريا'}),
  _CountryNames('LY', {'en': 'Libya', 'fr': 'Libye', 'ar': 'ليبيا'}),
  _CountryNames('LI', {'en': 'Liechtenstein', 'fr': 'Liechtenstein', 'ar': 'ليختنشتاين'}),
  _CountryNames('LT', {'en': 'Lithuania', 'fr': 'Lituanie', 'ar': 'ليتوانيا'}),
  _CountryNames('LU', {'en': 'Luxembourg', 'fr': 'Luxembourg', 'ar': 'لوكسمبورغ'}),
  _CountryNames('MO', {'en': 'Macau', 'fr': 'Macao', 'ar': 'ماكاو'}),
  _CountryNames('MG', {'en': 'Madagascar', 'fr': 'Madagascar', 'ar': 'مدغشقر'}),
  _CountryNames('MW', {'en': 'Malawi', 'fr': 'Malawi', 'ar': 'مالاوي'}),
  _CountryNames('MY', {'en': 'Malaysia', 'fr': 'Malaisie', 'ar': 'ماليزيا'}),
  _CountryNames('MV', {'en': 'Maldives', 'fr': 'Maldives', 'ar': 'جزر المالديف'}),
  _CountryNames('ML', {'en': 'Mali', 'fr': 'Mali', 'ar': 'مالي'}),
  _CountryNames('MT', {'en': 'Malta', 'fr': 'Malte', 'ar': 'مالطا'}),
  _CountryNames('MH', {'en': 'Marshall Islands', 'fr': 'Îles Marshall', 'ar': 'جزر مارشال'}),
  _CountryNames('MR', {'en': 'Mauritania', 'fr': 'Mauritanie', 'ar': 'موريتانيا'}),
  _CountryNames('MU', {'en': 'Mauritius', 'fr': 'Maurice', 'ar': 'موريشيوس'}),
  _CountryNames('MX', {'en': 'Mexico', 'fr': 'Mexique', 'ar': 'المكسيك'}),
  _CountryNames('FM', {'en': 'Micronesia', 'fr': 'Micronésie', 'ar': 'ميكرونيزيا'}),
  _CountryNames('MD', {'en': 'Moldova', 'fr': 'Moldavie', 'ar': 'مولدوفا'}),
  _CountryNames('MC', {'en': 'Monaco', 'fr': 'Monaco', 'ar': 'موناكو'}),
  _CountryNames('MN', {'en': 'Mongolia', 'fr': 'Mongolie', 'ar': 'منغوليا'}),
  _CountryNames('ME', {'en': 'Montenegro', 'fr': 'Monténégro', 'ar': 'الجبل الأسود'}),
  _CountryNames('MA', {'en': 'Morocco', 'fr': 'Maroc', 'ar': 'المغرب'}),
  _CountryNames('MZ', {'en': 'Mozambique', 'fr': 'Mozambique', 'ar': 'موزمبيق'}),
  _CountryNames('MM', {'en': 'Myanmar', 'fr': 'Myanmar', 'ar': 'ميانمار'}),
  _CountryNames('NA', {'en': 'Namibia', 'fr': 'Namibie', 'ar': 'ناميبيا'}),
  _CountryNames('NR', {'en': 'Nauru', 'fr': 'Nauru', 'ar': 'ناورو'}),
  _CountryNames('NP', {'en': 'Nepal', 'fr': 'Népal', 'ar': 'نيبال'}),
  _CountryNames('NL', {'en': 'Netherlands', 'fr': 'Pays-Bas', 'ar': 'هولندا'}),
  _CountryNames('NZ', {'en': 'New Zealand', 'fr': 'Nouvelle-Zélande', 'ar': 'نيوزيلندا'}),
  _CountryNames('NI', {'en': 'Nicaragua', 'fr': 'Nicaragua', 'ar': 'نيكاراغوا'}),
  _CountryNames('NE', {'en': 'Niger', 'fr': 'Niger', 'ar': 'النيجر'}),
  _CountryNames('NG', {'en': 'Nigeria', 'fr': 'Nigeria', 'ar': 'نيجيريا'}),
  _CountryNames('MK', {'en': 'North Macedonia', 'fr': 'Macédoine du Nord', 'ar': 'مقدونيا الشمالية'}),
  _CountryNames('NO', {'en': 'Norway', 'fr': 'Norvège', 'ar': 'النرويج'}),
  _CountryNames('OM', {'en': 'Oman', 'fr': 'Oman', 'ar': 'عُمان'}),
  _CountryNames('PK', {'en': 'Pakistan', 'fr': 'Pakistan', 'ar': 'باكستان'}),
  _CountryNames('PW', {'en': 'Palau', 'fr': 'Palaos', 'ar': 'بالاو'}),
  _CountryNames('PA', {'en': 'Panama', 'fr': 'Panama', 'ar': 'بنما'}),
  _CountryNames('PG', {'en': 'Papua New Guinea', 'fr': 'Papouasie-Nouvelle-Guinée', 'ar': 'بابوا غينيا الجديدة'}),
  _CountryNames('PY', {'en': 'Paraguay', 'fr': 'Paraguay', 'ar': 'باراغواي'}),
  _CountryNames('PE', {'en': 'Peru', 'fr': 'Pérou', 'ar': 'بيرو'}),
  _CountryNames('PH', {'en': 'Philippines', 'fr': 'Philippines', 'ar': 'الفلبين'}),
  _CountryNames('PL', {'en': 'Poland', 'fr': 'Pologne', 'ar': 'بولندا'}),
  _CountryNames('PT', {'en': 'Portugal', 'fr': 'Portugal', 'ar': 'البرتغال'}),
  _CountryNames('QA', {'en': 'Qatar', 'fr': 'Qatar', 'ar': 'قطر'}),
  _CountryNames('RO', {'en': 'Romania', 'fr': 'Roumanie', 'ar': 'رومانيا'}),
  _CountryNames('RU', {'en': 'Russia', 'fr': 'Russie', 'ar': 'روسيا'}),
  _CountryNames('RW', {'en': 'Rwanda', 'fr': 'Rwanda', 'ar': 'رواندا'}),
  _CountryNames('KN', {'en': 'Saint Kitts and Nevis', 'fr': 'Saint-Christophe-et-Niévès', 'ar': 'سانت كيتس ونيفيس'}),
  _CountryNames('LC', {'en': 'Saint Lucia', 'fr': 'Sainte-Lucie', 'ar': 'سانت لوسيا'}),
  _CountryNames('VC', {'en': 'Saint Vincent and the Grenadines', 'fr': 'Saint-Vincent-et-les-Grenadines', 'ar': 'سانت فينسنت والغرينادين'}),
  _CountryNames('WS', {'en': 'Samoa', 'fr': 'Samoa', 'ar': 'ساموا'}),
  _CountryNames('SM', {'en': 'San Marino', 'fr': 'Saint-Marin', 'ar': 'سان مارينو'}),
  _CountryNames('ST', {'en': 'Sao Tome and Principe', 'fr': 'Sao Tomé-et-Principe', 'ar': 'ساو تومي وبرينسيب'}),
  _CountryNames('SA', {'en': 'Saudi Arabia', 'fr': 'Arabie saoudite', 'ar': 'المملكة العربية السعودية'}),
  _CountryNames('SN', {'en': 'Senegal', 'fr': 'Sénégal', 'ar': 'السنغال'}),
  _CountryNames('RS', {'en': 'Serbia', 'fr': 'Serbie', 'ar': 'صربيا'}),
  _CountryNames('SC', {'en': 'Seychelles', 'fr': 'Seychelles', 'ar': 'سيشل'}),
  _CountryNames('SL', {'en': 'Sierra Leone', 'fr': 'Sierra Leone', 'ar': 'سيراليون'}),
  _CountryNames('SG', {'en': 'Singapore', 'fr': 'Singapour', 'ar': 'سنغافورة'}),
  _CountryNames('SK', {'en': 'Slovakia', 'fr': 'Slovaquie', 'ar': 'سلوفاكيا'}),
  _CountryNames('SI', {'en': 'Slovenia', 'fr': 'Slovénie', 'ar': 'سلوفينيا'}),
  _CountryNames('SB', {'en': 'Solomon Islands', 'fr': 'Îles Salomon', 'ar': 'جزر سليمان'}),
  _CountryNames('SO', {'en': 'Somalia', 'fr': 'Somalie', 'ar': 'الصومال'}),
  _CountryNames('ZA', {'en': 'South Africa', 'fr': 'Afrique du Sud', 'ar': 'جنوب أفريقيا'}),
  _CountryNames('SS', {'en': 'South Sudan', 'fr': 'Soudan du Sud', 'ar': 'جنوب السودان'}),
  _CountryNames('ES', {'en': 'Spain', 'fr': 'Espagne', 'ar': 'إسبانيا'}),
  _CountryNames('LK', {'en': 'Sri Lanka', 'fr': 'Sri Lanka', 'ar': 'سريلانكا'}),
  _CountryNames('SD', {'en': 'Sudan', 'fr': 'Soudan', 'ar': 'السودان'}),
  _CountryNames('SR', {'en': 'Suriname', 'fr': 'Suriname', 'ar': 'سورينام'}),
  _CountryNames('SE', {'en': 'Sweden', 'fr': 'Suède', 'ar': 'السويد'}),
  _CountryNames('CH', {'en': 'Switzerland', 'fr': 'Suisse', 'ar': 'سويسرا'}),
  _CountryNames('SY', {'en': 'Syria', 'fr': 'Syrie', 'ar': 'سوريا'}),
  _CountryNames('TW', {'en': 'Taiwan', 'fr': 'Taïwan', 'ar': 'تايوان'}),
  _CountryNames('TJ', {'en': 'Tajikistan', 'fr': 'Tadjikistan', 'ar': 'طاجيكستان'}),
  _CountryNames('TZ', {'en': 'Tanzania', 'fr': 'Tanzanie', 'ar': 'تنزانيا'}),
  _CountryNames('TH', {'en': 'Thailand', 'fr': 'Thaïlande', 'ar': 'تايلاند'}),
  _CountryNames('TL', {'en': 'Timor-Leste', 'fr': 'Timor oriental', 'ar': 'تيمور الشرقية'}),
  _CountryNames('TG', {'en': 'Togo', 'fr': 'Togo', 'ar': 'توغو'}),
  _CountryNames('TO', {'en': 'Tonga', 'fr': 'Tonga', 'ar': 'تونغا'}),
  _CountryNames('TT', {'en': 'Trinidad and Tobago', 'fr': 'Trinité-et-Tobago', 'ar': 'ترينيداد وتوباغو'}),
  _CountryNames('TN', {'en': 'Tunisia', 'fr': 'Tunisie', 'ar': 'تونس'}),
  _CountryNames('TR', {'en': 'Turkey', 'fr': 'Turquie', 'ar': 'تركيا'}),
  _CountryNames('TM', {'en': 'Turkmenistan', 'fr': 'Turkménistan', 'ar': 'تركمانستان'}),
  _CountryNames('TV', {'en': 'Tuvalu', 'fr': 'Tuvalu', 'ar': 'توفالو'}),
  _CountryNames('UG', {'en': 'Uganda', 'fr': 'Ouganda', 'ar': 'أوغندا'}),
  _CountryNames('UA', {'en': 'Ukraine', 'fr': 'Ukraine', 'ar': 'أوكرانيا'}),
  _CountryNames('AE', {'en': 'United Arab Emirates', 'fr': 'Émirats arabes unis', 'ar': 'الإمارات العربية المتحدة'}),
  _CountryNames('GB', {'en': 'United Kingdom', 'fr': 'Royaume-Uni', 'ar': 'المملكة المتحدة'}),
  _CountryNames('US', {'en': 'United States', 'fr': 'États-Unis', 'ar': 'الولايات المتحدة'}),
  _CountryNames('UY', {'en': 'Uruguay', 'fr': 'Uruguay', 'ar': 'الأوروغواي'}),
  _CountryNames('UZ', {'en': 'Uzbekistan', 'fr': 'Ouzbékistan', 'ar': 'أوزبكستان'}),
  _CountryNames('VU', {'en': 'Vanuatu', 'fr': 'Vanuatu', 'ar': 'فانواتو'}),
  _CountryNames('VA', {'en': 'Vatican City', 'fr': 'Cité du Vatican', 'ar': 'الفاتيكان'}),
  _CountryNames('VE', {'en': 'Venezuela', 'fr': 'Venezuela', 'ar': 'فنزويلا'}),
  _CountryNames('VN', {'en': 'Vietnam', 'fr': 'Viêt Nam', 'ar': 'فيتنام'}),
  _CountryNames('YE', {'en': 'Yemen', 'fr': 'Yémen', 'ar': 'اليمن'}),
  _CountryNames('ZM', {'en': 'Zambia', 'fr': 'Zambie', 'ar': 'زامبيا'}),
  _CountryNames('ZW', {'en': 'Zimbabwe', 'fr': 'Zimbabwe', 'ar': 'زيمبابوي'}),
];

class _CountryNames {
  final String code;
  final Map<String, String> names;
  const _CountryNames(this.code, this.names);
}

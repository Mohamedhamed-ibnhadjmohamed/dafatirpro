import '../../data/models/country_model.dart';
import '../helpers/country_helper.dart';

class CountryService {
  final String langCode;

  CountryService(this.langCode);

  List<CountryModel> getAll() => CountryHelper.allCountries(langCode);

  List<CountryModel> search(String query) => CountryHelper.search(query, langCode);

  CountryModel? byCode(String code) => CountryHelper.getCountry(code, langCode);

  String getFlag(String countryCode) => CountryHelper.getFlagEmoji(countryCode);
}

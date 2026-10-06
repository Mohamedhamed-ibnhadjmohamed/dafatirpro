import '../../data/models/currency_model.dart';
import '../helpers/country_helper.dart';

class CurrencyService {
  List<CurrencyModel> getAll() => CurrencyHelper.all;

  List<CurrencyModel> search(String query) => CurrencyHelper.search(query);

  CurrencyModel? byCode(String code) => CurrencyHelper.byCode(code);

  String getSymbol(String code) => CurrencyHelper.symbol(code);

  Future<double> getExchangeRate(String from, String to) async {
    // TODO: intégrer une API de taux de change (ex: exchangerate-api.com, fixer.io)
    // Pour l'instant, retourne 1.0 (pas de conversion)
    return 1.0;
  }

  Future<Map<String, double>> getAllRates(String base) async {
    // TODO: API de taux de change
    return {base: 1.0};
  }
}

import 'package:dafatirpro/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMoney', () {
    test('formate un montant nul', () {
      expect(formatMoney(0), '0,00');
    });

    test('utilise la virgule décimale et l’espace des milliers', () {
      expect(formatMoney(1234.5), '1 234,50');
      expect(formatMoney(1234567.891), '1 234 567,89');
    });

    test('arrondit à deux décimales', () {
      expect(formatMoney(12.345), '12,35');
      expect(formatMoney(0.004), '0,00');
    });

    test('utilise le signe moins typographique', () {
      expect(formatMoney(-1234.5), '−1 234,50');
    });
  });

  group('moneyWithCurrency', () {
    test('ajoute le symbole après le montant', () {
      expect(moneyWithCurrency(1200, 'DT'), '1 200,00 DT');
      expect(moneyWithCurrency(-50, '€'), '−50,00 €');
    });
  });
}

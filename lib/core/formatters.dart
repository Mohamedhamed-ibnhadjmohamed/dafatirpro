/// Formatage compact des montants pour l'interface.
///
/// Les montants restent lisibles à la française : espace fine entre les
/// milliers et virgule décimale. Le signe moins typographique évite l'effet
/// « trait d'union » des négatifs.
String formatMoney(double value) {
  final negative = value < 0;
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]} ',
  );
  return '${negative ? '−' : ''}$whole,${parts[1]}';
}

String moneyWithCurrency(double value, String currency) =>
    '${formatMoney(value)} $currency';

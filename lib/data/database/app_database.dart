/// Configuration de la base de données SQLite de l'application.
/// Contient les noms de la base et de toutes les tables utilisées.
class AppDatabase {
  /// Nom du fichier de la base de données.
  static const String dbName = 'dafatir.db';

  /// Table des utilisateurs.
  static const String usersTable = 'users';
  /// Table des comptes/registres.
  static const String ledgersTable = 'ledgers';
  /// Table des écritures comptables.
  static const String entriesTable = 'entries';
  /// Table des codes de recharge.
  static const String redeemCodesTable = 'redeem_codes';
}

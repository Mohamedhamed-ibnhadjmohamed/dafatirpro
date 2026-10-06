/// Plus de limites Pro : toutes les fonctionnalités sont gratuites.
/// Le manager est conservé pour compatibilité avec les tests existants.
class ProManager {
  static final ProManager instance = ProManager._();
  ProManager._();

  static const int maxFreeLedgers = 999999;
  static const int maxFreeEntries = 999999;

  Future<void> init() async {}

  bool get isPro => true;

  Future<void> activatePro() async {}

  bool canCreateLedger(int currentCount) => true;

  bool canAddEntry(int currentCount) => true;

  bool get canExport => true;
  bool get canBackup => true;
  bool get canUseRecurring => true;
  bool get canSetBudget => true;
}

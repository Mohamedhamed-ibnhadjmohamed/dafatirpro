import 'package:flutter/material.dart';
import 'pro_manager.dart';

/// Provider conservé pour compatibilité. Toutes les fonctionnalités sont gratuites.
class ProProvider extends ChangeNotifier {
  final ProManager _manager;
  ProProvider(this._manager);

  bool get isPro => true;

  Future<void> activatePro() async {
    await _manager.activatePro();
    notifyListeners();
  }

  bool canCreateLedger(int count) => true;
  bool canAddEntry(int count) => true;
  bool get canExport => true;
  bool get canBackup => true;
  bool get canUseRecurring => true;
  bool get canSetBudget => true;
}

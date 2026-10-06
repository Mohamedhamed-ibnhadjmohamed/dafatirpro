import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/core/pro_manager.dart';

void main() {
  group('ProManager — tout est gratuit', () {
    test('isPro is always true', () {
      expect(ProManager.instance.isPro, true);
    });

    test('canCreateLedger always allows', () {
      expect(ProManager.instance.canCreateLedger(0), true);
      expect(ProManager.instance.canCreateLedger(999), true);
      expect(ProManager.instance.canCreateLedger(999999), true);
    });

    test('canAddEntry always allows', () {
      expect(ProManager.instance.canAddEntry(0), true);
      expect(ProManager.instance.canAddEntry(999), true);
      expect(ProManager.instance.canAddEntry(999999), true);
    });

    test('canExport, canBackup, canUseRecurring, canSetBudget always true', () {
      expect(ProManager.instance.canExport, true);
      expect(ProManager.instance.canBackup, true);
      expect(ProManager.instance.canUseRecurring, true);
      expect(ProManager.instance.canSetBudget, true);
    });
  });
}

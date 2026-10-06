import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/core/entry_categories.dart';

void main() {
  group('EntryCategory', () {
    test('all contains 6 categories', () {
      expect(EntryCategory.all.length, 6);
    });

    test('fromKey returns correct category', () {
      final cat = EntryCategory.fromKey('food');
      expect(cat, isNotNull);
      expect(cat!.key, 'food');
    });

    test('fromKey returns null for unknown key', () {
      expect(EntryCategory.fromKey('unknown'), isNull);
    });

    test('fromKey returns null for null', () {
      expect(EntryCategory.fromKey(null), isNull);
    });

    test('localizedName returns correct FR names', () {
      expect(EntryCategory.fromKey('food')!.localizedName('fr'), 'Alimentation');
      expect(EntryCategory.fromKey('transport')!.localizedName('fr'), 'Transport');
      expect(EntryCategory.fromKey('studies')!.localizedName('fr'), 'Études');
      expect(EntryCategory.fromKey('health')!.localizedName('fr'), 'Santé');
      expect(EntryCategory.fromKey('leisure')!.localizedName('fr'), 'Loisirs');
      expect(EntryCategory.fromKey('subscriptions')!.localizedName('fr'), 'Abonnements');
    });

    test('localizedName returns correct EN names', () {
      expect(EntryCategory.fromKey('food')!.localizedName('en'), 'Food');
      expect(EntryCategory.fromKey('health')!.localizedName('en'), 'Health');
    });

    test('localizedName returns correct AR names', () {
      expect(EntryCategory.fromKey('food')!.localizedName('ar'), 'طعام');
      expect(EntryCategory.fromKey('subscriptions')!.localizedName('ar'), 'اشتراكات');
    });

    test('defaultType is expense for all predefined categories', () {
      for (final cat in EntryCategory.all) {
        expect(cat.defaultType, 'expense');
      }
    });

    test('each category has a unique key', () {
      final keys = EntryCategory.all.map((c) => c.key).toSet();
      expect(keys.length, EntryCategory.all.length);
    });
  });
}

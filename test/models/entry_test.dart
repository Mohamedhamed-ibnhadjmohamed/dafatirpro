import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/data/models/entry.dart';

void main() {
  group('Entry model', () {
    test('fromMap creates Entry correctly', () {
      final map = {
        'id': 1,
        'ledger_id': 10,
        'type': 'expense',
        'amount': 50.0,
        'description': 'Test entry',
        'category': 'food',
        'date': '2026-05-29',
        'is_recurring': 1,
        'frequency': 'weekly',
      };
      final entry = Entry.fromMap(map);
      expect(entry.id, 1);
      expect(entry.ledgerId, 10);
      expect(entry.type, EntryType.expense);
      expect(entry.amount, 50.0);
      expect(entry.description, 'Test entry');
      expect(entry.category, 'food');
      expect(entry.date, DateTime(2026, 5, 29));
      expect(entry.isRecurring, true);
      expect(entry.frequency, RecurrenceFrequency.weekly);
    });

    test('fromMap handles null category and optional fields', () {
      final map = {
        'id': 2,
        'ledger_id': 20,
        'type': 'income',
        'amount': 100.0,
        'description': null,
        'category': null,
        'date': '2026-01-01',
        'is_recurring': 0,
        'frequency': null,
      };
      final entry = Entry.fromMap(map);
      expect(entry.description, null);
      expect(entry.category, null);
      expect(entry.isRecurring, false);
      expect(entry.frequency, null);
    });

    test('toMap produces correct map', () {
      final entry = Entry(
        id: 3,
        ledgerId: 30,
        type: EntryType.expense,
        amount: 25.5,
        description: 'Transport',
        category: 'transport',
        date: DateTime(2026, 6, 1),
        isRecurring: true,
        frequency: RecurrenceFrequency.monthly,
      );
      final map = entry.toMap();
      expect(map['id'], 3);
      expect(map['ledger_id'], 30);
      expect(map['type'], 'expense');
      expect(map['amount'], 25.5);
      expect(map['description'], 'Transport');
      expect(map['category'], 'transport');
      expect(map['date'], '2026-06-01');
      expect(map['is_recurring'], 1);
      expect(map['frequency'], 'monthly');
    });

    test('toMap omits null description and category', () {
      final entry = Entry(
        ledgerId: 40,
        type: EntryType.income,
        amount: 200.0,
        date: DateTime(2026, 3, 15),
      );
      final map = entry.toMap();
      expect(map['description'], null);
      expect(map['category'], null);
      expect(map['is_recurring'], 0);
    });

    test('round-trip preserves all fields', () {
      final original = Entry(
        id: 5,
        ledgerId: 50,
        type: EntryType.expense,
        amount: 99.99,
        description: 'Courses',
        category: 'food',
        date: DateTime(2026, 7, 4),
        isRecurring: false,
        frequency: null,
      );
      final map = original.toMap();
      final restored = Entry.fromMap(map);
      expect(restored.id, original.id);
      expect(restored.ledgerId, original.ledgerId);
      expect(restored.type, original.type);
      expect(restored.amount, original.amount);
      expect(restored.description, original.description);
      expect(restored.category, original.category);
      expect(restored.date, original.date);
      expect(restored.isRecurring, original.isRecurring);
      expect(restored.frequency, original.frequency);
    });

    test('copyWith creates modified copy', () {
      final original = Entry(
        id: 1,
        ledgerId: 10,
        type: EntryType.income,
        amount: 100.0,
        description: 'Original',
        date: DateTime(2026, 1, 1),
      );
      final modified = original.copyWith(
        type: EntryType.expense,
        amount: 200.0,
        isArchived: true,
      );
      expect(modified.id, 1);
      expect(modified.type, EntryType.expense);
      expect(modified.amount, 200.0);
      expect(modified.isArchived, true);
      expect(modified.description, 'Original');
    });
  });
}

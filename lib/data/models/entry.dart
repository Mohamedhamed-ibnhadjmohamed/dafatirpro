enum EntryType { income, expense }

enum RecurrenceFrequency { daily, weekly, monthly, yearly }

class Entry {
  final int? id;
  final int ledgerId;
  final EntryType type;
  final double amount;
  final String? description;
  final String? category;
  final DateTime date;
  final bool isRecurring;
  final RecurrenceFrequency? frequency;
  final DateTime? updatedAt;
  final String? paymentMethod;
  final bool isArchived;

  const Entry({
    this.id,
    required this.ledgerId,
    required this.type,
    required this.amount,
    this.description,
    this.category,
    required this.date,
    this.isRecurring = false,
    this.frequency,
    this.updatedAt,
    this.paymentMethod,
    this.isArchived = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'ledger_id': ledgerId,
        'type': type.name,
        'amount': amount,
        'description': description,
        'category': category,
        'date': date.toIso8601String().substring(0, 10),
        'is_recurring': isRecurring ? 1 : 0,
        'frequency': frequency?.name,
        'updated_at': updatedAt?.toIso8601String(),
        'payment_method': paymentMethod,
        'is_archived': isArchived ? 1 : 0,
      };

  factory Entry.fromMap(Map<String, dynamic> map) => Entry(
        id: map['id'] as int?,
        ledgerId: map['ledger_id'] as int? ?? 0,
        type: EntryType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => EntryType.expense,
        ),
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        description: map['description'] as String?,
        category: map['category'] as String?,
        date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
        isRecurring: (map['is_recurring'] as int? ?? 0) == 1,
        frequency: map['frequency'] != null
            ? RecurrenceFrequency.values.firstWhere(
                (e) => e.name == map['frequency'],
                orElse: () => RecurrenceFrequency.monthly,
              )
            : null,
        updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'] as String) : null,
        paymentMethod: map['payment_method'] as String?,
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
      );

  Entry copyWith({
    int? id,
    int? ledgerId,
    EntryType? type,
    double? amount,
    String? description,
    String? category,
    DateTime? date,
    bool? isRecurring,
    RecurrenceFrequency? frequency,
    DateTime? updatedAt,
    String? paymentMethod,
    bool? isArchived,
  }) =>
      Entry(
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        category: category ?? this.category,
        date: date ?? this.date,
        isRecurring: isRecurring ?? this.isRecurring,
        frequency: frequency ?? this.frequency,
        updatedAt: updatedAt ?? this.updatedAt,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        isArchived: isArchived ?? this.isArchived,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Entry && id == other.id && ledgerId == other.ledgerId && type == other.type && amount == other.amount;

  @override
  int get hashCode => Object.hash(id, ledgerId, type, amount);
}

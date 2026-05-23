class Entry {
  int? id;
  int ledgerId;
  String type; // income / expense
  double amount;
  String? description;
  String date;

  Entry({
    this.id,
    required this.ledgerId,
    required this.type,
    required this.amount,
    this.description,
    required this.date,
  });

  /// 🔄 Convertir objet -> Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ledger_id': ledgerId,
      'type': type,
      'amount': amount,
      'description': description,
      'date': date,
    };
  }

  /// 🔄 Convertir Map -> objet
  factory Entry.fromMap(Map<String, dynamic> map) {
    return Entry(
      id: map['id'],
      ledgerId: map['ledger_id'],
      type: map['type'],
      amount: map['amount'],
      description: map['description'],
      date: map['date'],
    );
  }
}
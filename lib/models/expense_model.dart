/// Simple expense model per PRD requirements
/// Only contains: amount, description, date
/// No categories, tags, or person assignment
class ExpenseModel {
  final String id;
  final double amount;
  final String description;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.amount,
    required this.description,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
      };

  factory ExpenseModel.fromMap(Map map) => ExpenseModel(
        id: map['id'] ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        description: map['description'] ?? '',
        date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      );
}

class ExpenseModel {
  final String id;
  final String personName;
  final double amount;
  final String description;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.personName,
    required this.amount,
    required this.description,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'personName': personName,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
      };

  factory ExpenseModel.fromMap(Map map) => ExpenseModel(
        id: map['id'],
        personName: map['personName'],
        amount: (map['amount'] as num).toDouble(),
        description: map['description'] ?? '',
        date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      );
}

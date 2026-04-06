class TransactionParams {
  final String userId;
  final String type; // 'income' or 'expense'
  final double amount;
  final int categoryId;
  final int accountId;
  final DateTime date;
  final String? notes;
  final int? editId;

  const TransactionParams({
    required this.userId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    required this.date,
    this.notes,
    this.editId
  });

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'type': type,
    'amount': amount,
    'category_id': categoryId,
    'account_id': accountId,
    'date': date.toIso8601String().split('T')[0],
    'notes': notes,
    'created_at': DateTime.now().toIso8601String(),
    'updated_at': DateTime.now().toIso8601String(),
  };
}

import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final int id;
  final String type; // 'income' or 'expense'
  final double amount;
  final int categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final int accountId;
  final String? accountName;
  final String? accountType;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.accountId,
    this.accountName,
    this.accountType,
    required this.date,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      type: json['type'],
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['category_id'],
      categoryName: json['categories'] != null ? json['categories']['name'] : null,
      categoryIcon: json['categories'] != null ? json['categories']['icon'] : null,
      categoryColor: json['categories'] != null ? json['categories']['color'] : null,
      accountId: json['account_id'],
      accountName: json['accounts'] != null ? json['accounts']['name'] : null,
      accountType: json['accounts'] != null ? json['accounts']['type'] : null,
      date: DateTime.parse(json['date']),
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  @override
  List<Object?> get props => [id, type, amount, categoryId, accountId, date, notes];
}
import 'package:equatable/equatable.dart';

class Account extends Equatable{
  final int id;
  final int? userId;
  final String name;
  final String type;
  final double balance;

  const Account({
    required this.id,
    this.userId,
    required this.name,
    required this.type,
    required this.balance,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'],
    userId: json['user_id'],
    name: json['name'],
    type: json['type'],
    balance: (json['balance'] as num).toDouble(),
  );

  @override
  List<Object?> get props => [id, userId, name, type, balance];
}
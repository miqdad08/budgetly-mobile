import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final int? userId;
  final String name;
  final String type;
  final String icon;
  final String color;

  const Category({
    required this.id,
    this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'],
    userId: json['user_id'],
    name: json['name'],
    type: json['type'],
    icon: json['icon'] ?? 'category',
    color: json['color'] ?? 'slate',
  );

  @override
  List<Object?> get props => [id, userId, name, type, icon, color];
}
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? authUserId; // UUID dari auth.users

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.authUserId,
  });

  @override
  List<Object?> get props => [id, name, email, authUserId];
}


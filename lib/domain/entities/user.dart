class UserEntity {
  final String? id;
  final String email;
  final String username;
  final String role;
  final String? password;

  UserEntity({
    this.id,
    required this.email,
    required this.username,
    required this.role,
    required this.password,
  });
}

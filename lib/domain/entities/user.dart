import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:isar/isar.dart';

class UserEntity {
  final String? id; // Puede ser UUID o convertido desde el Id de Isar
  final String email;
  final String username;
  final String password; // ⚠️ Solo para uso local (offline)
  final String role; // 'administrador', 'gerente', 'vendedor'
  final int? storeId; // ID de tienda asignada
  final int? warehouseId; // ID de almacén asignado
  final bool isLoggedIn; // Flag de sesión local

  const UserEntity({
    required this.id,
    required this.email,
    required this.username,
    required this.password,
    required this.role,
    this.storeId,
    this.warehouseId,
    this.isLoggedIn = false,
  });

  /// Crea una copia modificada del usuario (inmutable)
  UserEntity copyWith({
    String? id,
    String? email,
    String? username,
    String? password,
    String? role,
    int? storeId,
    int? warehouseId,
    bool? isLoggedIn,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      storeId: storeId ?? this.storeId,
      warehouseId: warehouseId ?? this.warehouseId,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }

  /// Convierte la entidad a mapa (para Supabase o debug)
  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'username': username,
    'password': password,
    'role': role,
    'store_id': storeId,
    'warehouse_id': warehouseId,
  };

  /// Crea la entidad desde un mapa (para Supabase o Isar)
  factory UserEntity.fromMap(Map<String, dynamic> map) {
    return UserEntity(
      id: map['id'].toString(),
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? 'vendedor',
      storeId: map['storeId'],
      warehouseId: map['warehouseId'],
      isLoggedIn: map['isLoggedIn'] ?? false,
    );
  }

  UserModel toModel() {
    return UserModel()
      ..username = username
      ..email = email
      ..role = role
      ..storeId = storeId
      ..warehouseId = warehouseId
      ..isLoggedIn = isLoggedIn
      ..password = password;
  }

  @override
  String toString() =>
      'UserEntity(id: $id, email: $email, role: $role, storeId: $storeId, warehouseId: $warehouseId, isLoggedIn: $isLoggedIn)';
}

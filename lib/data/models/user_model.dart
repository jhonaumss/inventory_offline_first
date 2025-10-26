import 'package:isar/isar.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@collection
class UserModel {
  Id id = Isar.autoIncrement;
  late String email;
  late String username;
  late String role;
  late String password;
  late bool isLoggedIn = false;
  int? storeId;
  int? warehouseId;

  UserEntity toEntity() => UserEntity(
    id: id.toString(),
    email: email,
    username: username,
    role: role,
    password: password,
    storeId: storeId,
    warehouseId: warehouseId,
    isLoggedIn: isLoggedIn,
  );

  static UserModel fromEntity(UserEntity user) {
    final model = UserModel()
      ..email = user.email
      ..username = user.username
      ..role = user.role
      ..password = user.password ?? ''
      ..storeId = user.storeId
      ..warehouseId = user.warehouseId
      ..isLoggedIn = false;
    if (user.id != null) model.id = int.parse(user.id!);
    return model;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'username': username,
    'role': role,
    'password': password,
    'storeId': storeId,
    'warehouseId': warehouseId,
  };

  static UserModel fromMap(Map<String, dynamic> map) {
    return UserModel()
      ..id = map['id']
      ..email = map['email']
      ..username = map['username']
      ..role = map['role']
      ..password = map['password']
      ..storeId = map['storeId']
      ..warehouseId = map['warehouseId']
      ..isLoggedIn = false;
  }
}

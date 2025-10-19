import '../entities/user.dart';

abstract class UserRepository {
  Future<List<UserEntity>> getUsers({bool sync});
  Future<void> addUser(UserEntity user);
  Future<void> updateUser(UserEntity user);
  Future<void> deleteUser(String id);
  Future<UserEntity?> login(String email, String password);
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}

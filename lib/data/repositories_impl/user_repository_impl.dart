import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/repositories/user_repository.dart';
import 'package:inventory_onffline_first/data/datasources/local/user_local_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/remote/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<UserEntity>> getUsers({bool sync = false}) async {
    final localUsers = await localDataSource.getAllUsers();
    return localUsers.map((e) => e.toEntity()).toList();
    
  }

  @override
  Future<void> addUser(UserEntity user) async {
    await localDataSource.saveUser(UserModel.fromEntity(user));
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    await localDataSource.saveUser(UserModel.fromEntity(user));
  }

  @override
  Future<void> deleteUser(String id) async {
    await localDataSource.deleteUserByUserId(id);
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    final user = await localDataSource.login(email, password);
    return user?.toEntity();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await localDataSource.currentUser();
    return user?.toEntity();
  }

  @override
  Future<void> logout() => localDataSource.logout();
}

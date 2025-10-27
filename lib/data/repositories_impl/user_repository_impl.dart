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
    //if (!sync) return localUsers.map((e) => e.toEntity()).toList();

    // try {
    //   final remoteUsers = await remoteDataSource.getUsers();
    //   // sincroniza local con remoto
    //   await localDataSource.replaceAll(remoteUsers);
    //   return remoteUsers;
    // } catch (_) {
    //   return localUsers.map((e) => e.toEntity()).toList();
    // }
  }

  @override
  Future<void> addUser(UserEntity user) async {
    await localDataSource.saveUser(UserModel.fromEntity(user));
    // try {
    //   await remoteDataSource.addUser(user);
    // } catch (_) {
    //   // Guardar en cola de sincronización
    // }
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    await localDataSource.saveUser(UserModel.fromEntity(user));
    // try {
    //   await remoteDataSource.updateUser(user);
    // } catch (_) {}
  }

  @override
  Future<void> deleteUser(String id) async {
    await localDataSource.deleteUserByUserId(id);
    // try {
    //   await remoteDataSource.deleteUser(id);
    // } catch (_) {}
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    try {
      final user = await localDataSource.login(email, password);
      return user?.toEntity();
    } catch (_) {
      // final user = await remoteDataSource.login(email, password);
      // if (user != null)
      //   await localDataSource.saveUser(UserModel.fromEntity(user));
      // return user;
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await localDataSource.currentUser();
    return user?.toEntity();
  }

  @override
  Future<void> logout() => localDataSource.logout();
}

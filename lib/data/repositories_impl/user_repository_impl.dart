import 'package:inventory_onffline_first/data/datasources/local/user_local_datasource.dart';
import 'package:inventory_onffline_first/data/datasources/remote/user_remote_data_source.dart';
import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  /// Obtiene todos los usuarios. Si sync=true, primero sincroniza remoto → local
  @override
  Future<List<UserEntity>> getUsers({bool sync = false}) async {
    // if (sync) {
    //   final remoteUsers = await remoteDataSource.fetchUsers();
    //   for (var user in remoteUsers) {
    //     await localDataSource.saveUser(user);
    //   }
    // }
    final localUsers = await localDataSource.getAllUsers();
    return localUsers.map((e) => e.toEntity()).toList();
  }

  /// Agrega usuario tanto local como remoto
  @override
  Future<void> addUser(UserEntity user) async {
    final model = UserModel.fromEntity(user);
    await localDataSource.saveUser(model);
    //await remoteDataSource.addUser(model);
  }

  /// Elimina usuario tanto local como remoto
  @override
  Future<void> deleteUser(String userId) async {
    await localDataSource.deleteUserByUserId(userId);
    //await remoteDataSource.deleteUser(userId);
  }

  /// Login remoto → guardar local → retornar entidad
  @override
  Future<UserEntity?> login(String email, String password) async {
    // final remoteUser = await remoteDataSource.login(email, password);
    // if (remoteUser != null) {
    //   await localDataSource.login(remoteUser); // guarda como usuario actual
    //   return remoteUser.toEntity();
    // }
    // return null; //version
    // 1️⃣ Intentar login local
    // final localUser = await localDataSource.getUserByEmail(email);
    // if (localUser != null && localUser.password == password) {
    //   await localDataSource.login(localUser);
    //   return localUser.toEntity(); // login exitoso offline
    // }
    final user = await localDataSource.login(email, password);
    return user?.toEntity();

    // 2️⃣ Si no existe local, intentar login remoto
    // final remoteUser = await remoteDataSource.login(email, password);
    // if (remoteUser != null) {
    //   await localDataSource.saveUser(remoteUser); // guardar para offline
    //   await localDataSource.login(remoteUser);
    //   return remoteUser.toEntity();
    // }
    // 3️⃣ No encontrado
    //return null;
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    final model = UserModel.fromEntity(user);
    await localDataSource.saveUser(model);
  }

  /// Retorna el usuario actualmente logueado localmente
  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await localDataSource.currentUser();
    return user?.toEntity();
  }

  /// Logout: remoto + limpiar local
  @override
  Future<void> logout() async {
    //await remoteDataSource.logout();
    await localDataSource.logout();
  }
}

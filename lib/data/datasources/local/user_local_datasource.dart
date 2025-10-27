import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:isar/isar.dart';

class UserLocalDataSource {
  final IsarService _isarService;

  UserLocalDataSource(this._isarService);

  /// Trae todos los usuarios almacenados
  Future<List<UserModel>> getAllUsers() async {
    return await _isarService.isar.userModels.where().findAll();
  }

  /// Guarda o actualiza un usuario
  Future<void> saveUser(UserModel user) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.userModels.put(user);
    });
  }

  Future<UserModel?> getUserByEmail(String email) async {
    return await _isarService.isar.userModels
        .filter()
        .emailEqualTo(email)
        .findFirst();
  }

  Future<void> deleteUserByUserId(String userId) async {
    final user = await _isarService.isar.userModels
        .filter()
        .idEqualTo(int.parse(userId))
        .findFirst();
    if (user != null) {
      await _isarService.isar.writeTxn(() async {
        await _isarService.isar.userModels.delete(user.id);
      });
    }
  }

  /// Login local: guarda usuario como "actual"
  Future<UserModel?> login(String email, String password) async {
    final existingUser = await _isarService.isar.userModels
        .filter()
        .emailEqualTo(email)
        .passwordEqualTo(password)
        .findFirst();

    if (existingUser == null) return null;

    await _isarService.isar.writeTxn(() async {
      // Deslogear a todos los demás
      final allUsers = await _isarService.isar.userModels.where().findAll();
      for (final u in allUsers) {
        u.isLoggedIn = false;
        await _isarService.isar.userModels.put(u);
      }

      // Marcar al usuario autenticado
      existingUser.isLoggedIn = true;
      await _isarService.isar.userModels.put(existingUser);
    });
    return existingUser;
  }

  /// Logout local: elimina usuario actual
  Future<void> logout() async {
    await _isarService.isar.writeTxn(() async {
      final currentUser = await _isarService.isar.userModels
          .filter()
          .isLoggedInEqualTo(true)
          .findFirst();

      if (currentUser != null) {
        currentUser.isLoggedIn = false;
        await _isarService.isar.userModels.put(currentUser);
      }
    });
  }

  /// Retorna el usuario actualmente logueado
  Future<UserModel?> currentUser() async {
    return await _isarService.isar.userModels
        .filter()
        .isLoggedInEqualTo(true)
        .findFirst();
  }

  Future<void> replaceAll(List<UserEntity> users) async {
  await _isarService.isar.writeTxn(() async {
    await _isarService.isar.userModels.clear();
    final models = users.map((e) => UserModel.fromEntity(e)).toList();
    await _isarService.isar.userModels.putAll(models);
  });
}


  // ==========================
  // Métodos de usuario semilla
  // ==========================

  /// Verifica si existe un usuario con el email dado
  Future<bool> userExists(String email) async {
    final user = await getUserByEmail(email);
    return user != null;
  }

  /// Crea un usuario semilla
  Future<void> addUserSeed({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    final user = UserModel()
      ..email = email
      ..password =
          password
      ..username = username
      ..role = role
      ..isLoggedIn = false;
    await saveUser(user);
  }
}

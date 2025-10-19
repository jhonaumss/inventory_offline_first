import 'package:inventory_onffline_first/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserRemoteDataSource {
  final SupabaseClient _client;

  UserRemoteDataSource(this._client);

  /// Trae todos los usuarios
  Future<List<UserModel>> fetchUsers() async {
    final response = await _client.from('users').select();
    return (response as List).map((data) {
      return UserModel()
        ..id =
            data['id'] // id de Supabase
        ..username = data['username']
        ..email = data['email']
        ..role = data['role'];
    }).toList();
  }

  /// Agrega un usuario
  Future<void> addUser(UserModel user) async {
    await _client.from('users').insert({
      'username': user.username,
      'email': user.email,
      'role': user.role,
    });
  }

  /// Elimina un usuario
  Future<void> deleteUser(String userId) async {
    await _client.from('users').delete().eq('id', userId);
  }

  /// Login remoto usando Supabase Auth
  Future<UserModel?> login(String email, String password) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user != null) {
      return UserModel()
        ..id = int.parse(user.id)
        ..email = user.email ?? ''
        ..username = user.email?.split('@').first ?? ''
        ..role = 'user'; // opcional, podrías traer de una tabla roles
    }

    return null;
  }

  /// Logout remoto
  Future<void> logout() async {
    await _client.auth.signOut();
  }
}

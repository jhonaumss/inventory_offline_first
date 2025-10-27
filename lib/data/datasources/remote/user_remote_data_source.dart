import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';

class UserRemoteDataSource {
  final SupabaseClient client;
  static const String table = 'users';

  UserRemoteDataSource(this.client);

  Future<List<UserEntity>> getUsers() async {
    final response = await client.from(table).select();
    if (response.isEmpty) return [];
    return (response as List)
        .map((e) => UserEntity.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addUser(UserEntity user) async {
    await client.from(table).insert(user.toMap());
  }

  Future<void> updateUser(UserEntity user) async {
    if (user.id == null) throw Exception('User ID is required for update');
    await client.from(table).update(user.toMap()).eq('id', user.id!);
  }

  Future<void> deleteUser(String id) async {
    await client.from(table).delete().eq('id', id);
  }

  Future<UserEntity?> login(String email, String password) async {
    final response = await client
        .from(table)
        .select()
        .eq('email', email)
        .eq('password', password)
        .limit(1);
    if (response.isEmpty) return null;
    return UserEntity.fromMap(response.first);
  }

  Future<void> logout(String id) async {
    await client.from(table).update({'is_logged_in': false}).eq('id', id);
  }
}

import 'package:inventory_onffline_first/domain/repositories/user_repository.dart';

import '../../entities/user.dart';

class LoginUser {
  final UserRepository repository;

  LoginUser(this.repository);

  Future<UserEntity?> call(String email, String password) async {
    return await repository.login(email, password);
  }
}

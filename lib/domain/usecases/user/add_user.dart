import 'package:inventory_onffline_first/domain/entities/user.dart';

import '../../repositories/user_repository.dart';

class AddUser {
  final UserRepository repository;
  AddUser(this.repository);

  Future<void> call(UserEntity user) => repository.addUser(user);
}

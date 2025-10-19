import 'package:inventory_onffline_first/domain/repositories/user_repository.dart';
import '../../entities/user.dart';

class GetCurrentUser {
  final UserRepository repository;

  GetCurrentUser(this.repository);

  Future<UserEntity?> call() async {
    return await repository.getCurrentUser();
  }
}

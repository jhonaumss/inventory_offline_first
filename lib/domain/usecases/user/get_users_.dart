import 'package:inventory_onffline_first/domain/entities/user.dart';
import '../../repositories/user_repository.dart';

class GetUsers {
  final UserRepository repository;
  GetUsers(this.repository);

  Future<List<UserEntity>> call({bool sync = false}) {
    return repository.getUsers(sync: sync);
  }
}

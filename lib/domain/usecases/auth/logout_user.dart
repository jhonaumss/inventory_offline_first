import 'package:inventory_onffline_first/domain/repositories/user_repository.dart';

class LogoutUser {
  final UserRepository repository;

  LogoutUser(this.repository);

  Future<void> call() async {
    await repository.logout();
  }
}

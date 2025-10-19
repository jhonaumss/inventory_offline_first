import 'package:inventory_onffline_first/domain/repositories/store_repository.dart';

class DeleteStore {
  final StoreRepository repository;

  DeleteStore(this.repository);

  Future<void> call(int id) async {
    await repository.deleteStore(id);
  }
}

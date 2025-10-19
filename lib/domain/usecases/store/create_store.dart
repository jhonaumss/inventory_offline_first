import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/store_repository.dart';

class AddStore {
  final StoreRepository repository;

  AddStore(this.repository);

  Future<void> call(StoreEntity store) async {
    await repository.createStore(store);
  }
}

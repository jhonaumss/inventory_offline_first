import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/store_repository.dart';

class UpdateStore {
  final StoreRepository repository;

  UpdateStore(this.repository);

  Future<void> call(StoreEntity store) async {
    await repository.updateStore(store);
  }
}

import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/store_repository.dart';

class GetStores {
  final StoreRepository repository;

  GetStores(this.repository);

  Future<List<StoreEntity>> call() async {
    return await repository.getStores();
  }
}

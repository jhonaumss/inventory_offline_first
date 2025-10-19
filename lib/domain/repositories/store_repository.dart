import 'package:inventory_onffline_first/domain/entities/store_entity.dart';

abstract class StoreRepository {
  Future<List<StoreEntity>> getStores();
  Future<void> createStore(StoreEntity store);
  Future<void> updateStore(StoreEntity store);
  Future<void> deleteStore(int id);
}

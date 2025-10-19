import 'package:inventory_onffline_first/data/datasources/local/store_local_datasoure.dart';
import 'package:inventory_onffline_first/data/models/store_model.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/store_repository.dart';

class StoreRepositoryImpl implements StoreRepository {
  final StoreLocalDataSource localDataSource;

  StoreRepositoryImpl(this.localDataSource);

  @override
  Future<List<StoreEntity>> getStores() async {
    final models = await localDataSource.getAll();
    // Filter out any null models and convert to entities
    return models.whereType<StoreModel>().map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> createStore(StoreEntity store) async {
    final model = StoreModel.fromEntity(store);
    await localDataSource.save(model);
  }

  @override
  Future<void> updateStore(StoreEntity store) async {
    final model = StoreModel.fromEntity(store);
    await localDataSource.save(model);
  }

  @override
  Future<void> deleteStore(int id) async {
    await localDataSource.delete(id);
  }
}

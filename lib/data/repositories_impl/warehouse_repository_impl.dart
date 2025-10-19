import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/warehouse_repository.dart';
import 'package:inventory_onffline_first/data/models/warehouse_model.dart';
import 'package:inventory_onffline_first/data/datasources/local/warehouse_local_datasource.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final WarehouseLocalDataSource localDataSource;

  WarehouseRepositoryImpl(this.localDataSource);

  @override
  Future<List<WarehouseEntity>> getWarehouses() async {
    final models = await localDataSource.getAll();
    // Filter out any null models and convert to entities
    return models
        .whereType<WarehouseModel>()
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  Future<void> createWarehouse(WarehouseEntity warehouse) async {
    final model = WarehouseModel.fromEntity(warehouse);
    await localDataSource.save(model);
  }

  @override
  Future<void> updateWarehouse(WarehouseEntity warehouse) async {
    final model = WarehouseModel.fromEntity(warehouse);
    await localDataSource.save(model);
  }

  @override
  Future<void> deleteWarehouse(int id) async {
    await localDataSource.delete(id);
  }
}

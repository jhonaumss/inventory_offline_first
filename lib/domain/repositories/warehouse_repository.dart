import '../entities/warehouse_entity.dart';

abstract class WarehouseRepository {
  Future<List<WarehouseEntity>> getWarehouses();
  Future<void> createWarehouse(WarehouseEntity warehouse);
  Future<void> updateWarehouse(WarehouseEntity warehouse);
  Future<void> deleteWarehouse(int id);
}

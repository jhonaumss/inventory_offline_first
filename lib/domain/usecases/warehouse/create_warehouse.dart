import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/warehouse_repository.dart';

class AddWarehouse {
  final WarehouseRepository repository;

  AddWarehouse(this.repository);

  Future<void> call(WarehouseEntity warehouse) async {
    await repository.createWarehouse(warehouse);
  }
}

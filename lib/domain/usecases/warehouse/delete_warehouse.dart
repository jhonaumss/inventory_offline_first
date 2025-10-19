import 'package:inventory_onffline_first/domain/repositories/warehouse_repository.dart';

class DeleteWarehouse {
  final WarehouseRepository repository;

  DeleteWarehouse(this.repository);

  Future<void> call(int id) async {
    await repository.deleteWarehouse(id);
  }
}

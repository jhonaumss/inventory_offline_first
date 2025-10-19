import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/warehouse_repository.dart';

class GetWarehouses {
  final WarehouseRepository repository;

  GetWarehouses(this.repository);

  Future<List<WarehouseEntity>> call() async {
    return await repository.getWarehouses();
  }
}

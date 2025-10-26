import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/inventory_repository.dart';

class GetTransfers {
  final InventoryRepository repository;

  GetTransfers(this.repository);

  Future<List<TransferEntity>> call({
    int? storeId,
    int? warehouseId,
  }) {
    return repository.getTransfers(
      storeId: storeId,
      warehouseId: warehouseId,
    );
  }
}

// lib/domain/repositories/inventory_repository.dart
import '../entities/transfer_entity.dart';

abstract class InventoryRepository {
  Future<void> createTransfer(TransferEntity transfer);
  Future<List<TransferEntity>> getTransfers({int? storeId, int? warehouseId});
}

import 'package:inventory_onffline_first/data/datasources/local/transfer_local_datasource.dart';
import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final TransferLocalDataSource local;
  InventoryRepositoryImpl({required this.local});

  @override
  Future<void> createTransfer(TransferEntity transfer) async {
    await local.applyInventoryAdjustment(transfer);
    await local.saveTransfer(transfer);
    await local.enqueueTransferSync(transfer);
  }

  @override
  Future<List<TransferEntity>> getTransfers({
    int? storeId,
    int? warehouseId,
  }) async {
    return await local.getTransfers(storeId: storeId, warehouseId: warehouseId);
  }
}

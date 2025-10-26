import 'dart:convert';
import 'package:isar/isar.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';
import 'package:inventory_onffline_first/data/models/transfer_model.dart';
import 'package:inventory_onffline_first/data/models/sync_queue_model.dart';
import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';

class TransferLocalDataSource {
  final IsarService _isarService;
  TransferLocalDataSource(this._isarService);

  Future<void> saveTransfer(TransferEntity transfer) async {
    final model = TransferModel.fromEntity(transfer);
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.transferModels.put(model);
    });
  }

 Future<List<TransferEntity>> getTransfers({
  int? storeId,
  int? warehouseId,
}) async {
  final isar = _isarService.isar;

  final results = await isar.transferModels
      .filter()
      .optional(storeId != null, (q) => q.fromLocationIdEqualTo(storeId!))
      .optional(warehouseId != null, (q) => q.fromLocationIdEqualTo(warehouseId!))
      .findAll();

  return results.map((e) => e.toEntity()).toList();
}



  Future<void> applyInventoryAdjustment(TransferEntity transfer) async {
    final isar = _isarService.isar;

    await isar.writeTxn(() async {
      // 🔹 Restar en origen
      final origin = await isar.productModels
          .filter()
          .idEqualTo(transfer.productId)
          .findFirst();

      if (origin != null) {
        origin.quantity = (origin.quantity - transfer.quantity).clamp(
          0,
          1 << 31,
        );
        await isar.productModels.put(origin);
      }

      // 🔹 Sumar en destino
      ProductModel? destination;
      if (transfer.toLocationType == 'store') {
        destination = await isar.productModels
            .filter()
            .idEqualTo(transfer.productId)
            .and()
            .storeIdEqualTo(transfer.toLocationId)
            .findFirst();
      } else {
        destination = await isar.productModels
            .filter()
            .idEqualTo(transfer.productId)
            .and()
            .warehouseIdEqualTo(transfer.toLocationId)
            .findFirst();
      }

      if (destination != null) {
        destination.quantity += transfer.quantity;
        await isar.productModels.put(destination);
      } else {
        final newProduct = ProductModel()
          ..name = transfer.productName
          ..category = origin?.category ?? ''
          ..price = origin?.price ?? 0
          ..imageUrl = origin?.imageUrl ?? ''
          ..quantity = transfer.quantity
          ..storeId = transfer.toLocationType == 'store'
              ? transfer.toLocationId
              : null
          ..warehouseId = transfer.toLocationType == 'warehouse'
              ? transfer.toLocationId
              : null;
        await isar.productModels.put(newProduct);
      }
    });
  }

  Future<void> enqueueTransferSync(TransferEntity transfer) async {
    final q = SyncQueueModel()
      ..itemId = transfer.id
      ..entityType = 'transfer'
      ..operation = 'create'
      ..payload = jsonEncode(transfer.toMap())
      ..createdAt = DateTime.now()
      ..attempts = 0
      ..status = 'pending';

    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.syncQueueModels.put(q);
    });
  }
}

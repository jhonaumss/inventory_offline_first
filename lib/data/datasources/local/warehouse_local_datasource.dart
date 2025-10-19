import 'package:inventory_onffline_first/data/models/warehouse_model.dart';
import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:isar/isar.dart';

class WarehouseLocalDataSource {
  final IsarService _isarService;

  WarehouseLocalDataSource(this._isarService);

  Future<List<WarehouseModel>> getAll() async {
    return await _isarService.isar.warehouseModels.where().findAll();
  }

  Future<void> save(WarehouseModel model) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.warehouseModels.put(model);
    });
  }

  Future<void> delete(int id) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.warehouseModels.delete(id);
    });
  }
}

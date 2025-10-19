import 'package:inventory_onffline_first/data/models/store_model.dart';
import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:isar/isar.dart';

class StoreLocalDataSource {
  final IsarService _isarService;

  StoreLocalDataSource(this._isarService);

  Future<List<StoreModel>> getAll() async {
    return await _isarService.isar.storeModels.where().findAll();
  }

  Future<void> save(StoreModel model) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.storeModels.put(model);
    });
  }

  Future<void> delete(int id) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.storeModels.delete(id);
    });
  }
}

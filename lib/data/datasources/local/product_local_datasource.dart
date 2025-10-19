import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';
import 'package:isar/isar.dart';

class ProductLocalDataSource {
  final IsarService isarService;
  ProductLocalDataSource(this.isarService);

  Future<List<ProductModel>> getAll() async {
    return await isarService.isar.productModels.where().findAll();
  }

  Future<void> save(ProductModel model) async {
    await isarService.isar.writeTxn(() async {
      await isarService.isar.productModels.put(model);
    });
  }

  Future<void> delete(int id) async {
    await isarService.isar.writeTxn(() async {
      await isarService.isar.productModels.delete(id);
    });
  }
}

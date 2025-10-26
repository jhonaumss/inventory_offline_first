import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';
import 'package:inventory_onffline_first/data/models/product_model.dart';
import '../datasources/local/product_local_datasource.dart';
import '../datasources/remote/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDataSource local;
  final ProductRemoteDataSource remote;

  ProductRepositoryImpl({required this.local, required this.remote});

  @override
  Future<List<ProductEntity>> getProducts({
    bool sync = false,
    int? storeId,
    int? warehouseId,
  }) async {
    // if (sync) {
    //   final remoteProducts = await remote.fetchAll();
    //   for (var p in remoteProducts) {
    //     await local.save(p);
    //   }
    // }
    final localProducts = await local.getProductsFiltered(
      storeId: storeId,
      warehouseId: warehouseId,
    );

    return localProducts.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addProduct(ProductEntity product) async {
    final model = ProductModel.fromEntity(product);
    await local.save(model);
    //await remote.insert(model);
  }

  @override
  Future<void> updateProduct(ProductEntity product, bool? useWrite) async {
    final model = ProductModel.fromEntity(product);
    if (useWrite!) {
      await local.save(model);
    } else {
      await local.saveWhitoutWrite(model);
    }
  }

  @override
  Future<void> deleteProduct(int id) async {
    await local.delete(id);
    //await remote.delete(id);
  }
}

import 'package:inventory_onffline_first/domain/entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({
    bool sync,
    int? storeId,
    int? warehouseId,
  });
  Future<void> addProduct(ProductEntity product);
  Future<void> deleteProduct(int id);
  Future<void> updateProduct(ProductEntity product, bool? useWrite);
}

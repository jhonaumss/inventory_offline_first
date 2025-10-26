import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';

class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  Future<List<ProductEntity>> call({
    bool sync = false,
    int? storeId,
    int? warehouseId,
  }) async {
    return repository.getProducts(
      sync: sync,
      storeId: storeId,
      warehouseId: warehouseId,
    );
  }
}

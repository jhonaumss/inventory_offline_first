import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';

class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  Future<List<ProductEntity>> call() async {
    return await repository.getProducts();
  }
}

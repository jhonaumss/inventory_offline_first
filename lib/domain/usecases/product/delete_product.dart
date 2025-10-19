import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';

class DeleteProduct {
  final ProductRepository repository;

  DeleteProduct(this.repository);

  Future<void> call(int id) async {
    await repository.deleteProduct(id);
  }
}

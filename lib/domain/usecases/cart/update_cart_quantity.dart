import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';

class UpdateCartQuantity {
  final CartRepository repository;
  UpdateCartQuantity(this.repository);

  Future<void> call(int productId, int qty) => repository.updateQuantity(productId, qty);
}

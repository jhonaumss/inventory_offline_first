import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';

class RemoveFromCart {
  final CartRepository repository;
  RemoveFromCart(this.repository);

  Future<void> call(int productId) => repository.removeFromCart(productId);
}

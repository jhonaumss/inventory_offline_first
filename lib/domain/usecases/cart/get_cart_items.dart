import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';

class GetCartItems {
  final CartRepository repository;
  GetCartItems(this.repository);

  Future<List<CartItemEntity>> call() => repository.getItems();
}

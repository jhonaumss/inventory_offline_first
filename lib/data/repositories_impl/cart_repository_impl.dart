import 'package:inventory_onffline_first/data/datasources/local/cart_local_datasource.dart';
import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource local;

  CartRepositoryImpl({required this.local});

  @override
  Future<List<CartItemEntity>> getItems() => local.getItems();

  @override
  Future<void> addToCart(ProductEntity product, {int qty = 1}) =>
      local.addToCart(product, qty: qty);

  @override
  Future<void> updateQuantity(int productId, int qty) =>
      local.updateQuantity(productId, qty);

  @override
  Future<void> removeFromCart(int productId) => local.removeFromCart(productId);

  @override
  Future<double> getTotal() => local.getTotal();

  @override
  Future<CheckoutSummary> checkout({required String authorId}) =>
      local.checkout(authorId: authorId);
}

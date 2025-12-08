import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';

abstract class CartRepository {
  Future<List<CartItemEntity>> getItems();
  Future<void> addToCart(ProductEntity product, {int qty = 1});
  Future<void> updateQuantity(int productId, int qty);
  Future<void> removeFromCart(int productId);
  Future<double> getTotal();
  Future<CheckoutSummary> checkout({
    required String authorId,
    required CustomerInfo customerInfo,
  });
}

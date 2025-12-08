import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';

class CheckoutSummaryItemEntity {
  final ProductEntity product;
  final int quantity;
  final double subtotal;

  CheckoutSummaryItemEntity({required this.product, required this.quantity})
    : subtotal = product.price * quantity;
}

class CheckoutSummary {
  final List<CheckoutSummaryItemEntity> items;
  final double total;
  final DateTime createdAt;
  final CustomerInfo customerInfo;

  CheckoutSummary({
    required this.items,
    required this.total,
    required this.createdAt,
    required this.customerInfo,
  });
}

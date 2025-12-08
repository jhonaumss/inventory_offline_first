import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';

class CheckoutCart {
  final CartRepository repository;
  CheckoutCart(this.repository);

  Future<CheckoutSummary> call(String authorId, CustomerInfo customerInfo) =>
      repository.checkout(authorId: authorId, customerInfo: customerInfo);
}

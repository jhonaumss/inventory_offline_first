part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class LoadCartEvent extends CartEvent {}

class AddItemToCartEvent extends CartEvent {
  final ProductEntity product;
  final int qty;
  const AddItemToCartEvent(this.product, {this.qty = 1});
  @override
  List<Object?> get props => [product, qty];
}

class UpdateCartItemEvent extends CartEvent {
  final int productId;
  final int qty;
  const UpdateCartItemEvent(this.productId, this.qty);
  @override
  List<Object?> get props => [productId, qty];
}

class RemoveCartItemEvent extends CartEvent {
  final int productId;
  const RemoveCartItemEvent(this.productId);
  @override
  List<Object?> get props => [productId];
}

class CheckoutCartEvent extends CartEvent {
  final String authorId;
  const CheckoutCartEvent(this.authorId);
  @override
  List<Object?> get props => [authorId];
}

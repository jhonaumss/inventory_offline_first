part of 'cart_bloc.dart';

abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItemEntity> items;
  final double total;
  const CartLoaded(this.items, this.total);
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);
}

class CartCheckoutSuccess extends CartState {
  final CheckoutSummary summary;
  const CartCheckoutSuccess(this.summary);
}

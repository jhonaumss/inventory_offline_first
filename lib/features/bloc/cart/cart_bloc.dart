import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/add_to_cart.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/get_cart_items.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/update_cart_quantity.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/remove_from_cart.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/get_cart_total.dart';
import 'package:inventory_onffline_first/domain/usecases/cart/checkout_cart.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartItems getCartItems;
  final AddToCart addToCart;
  final UpdateCartQuantity updateCartQuantity;
  final RemoveFromCart removeFromCart;
  final GetCartTotal getCartTotal;
  final CheckoutCart checkoutCart;

  CartBloc({
    required this.getCartItems,
    required this.addToCart,
    required this.updateCartQuantity,
    required this.removeFromCart,
    required this.getCartTotal,
    required this.checkoutCart,
  }) : super(CartInitial()) {
    on<LoadCartEvent>(_onLoadCart);
    on<AddItemToCartEvent>(_onAddItem);
    on<UpdateCartItemEvent>(_onUpdateItem);
    on<RemoveCartItemEvent>(_onRemoveItem);
    on<CheckoutCartEvent>(_onCheckout);
  }

  Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final items = await getCartItems.call();
      final total = await getCartTotal.call();
      emit(CartLoaded(items, total));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onAddItem(
    AddItemToCartEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      await addToCart.call(event.product, qty: event.qty);
      final items = await getCartItems.call();
      final total = await getCartTotal.call();
      emit(CartLoaded(items, total));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onUpdateItem(
    UpdateCartItemEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      await updateCartQuantity.call(event.productId, event.qty);
      final items = await getCartItems.call();
      final total = await getCartTotal.call();
      emit(CartLoaded(items, total));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onRemoveItem(
    RemoveCartItemEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      await removeFromCart.call(event.productId);
      final items = await getCartItems.call();
      final total = await getCartTotal.call();
      emit(CartLoaded(items, total));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onCheckout(
    CheckoutCartEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final sales = await checkoutCart.call(event.authorId, event.customerInfo);
      emit(CartCheckoutSuccess(sales));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }
}
// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
// import 'package:inventory_onffline_first/domain/usecases/cart/add_to_cart.dart';
// import 'package:inventory_onffline_first/domain/usecases/cart/update_cart_quantity.dart';
// import 'package:inventory_onffline_first/domain/usecases/cart/remove_from_cart.dart';
// import 'package:inventory_onffline_first/domain/usecases/cart/checkout_cart.dart';

// part 'cart_event.dart';
// part 'cart_state.dart';

// class CartBloc extends Bloc<CartEvent, CartState> {
//   final AddToCart addToCart;
//   final UpdateCartQuantity updateCartQuantity;
//   final RemoveFromCart removeFromCart;
//   final CheckoutCart checkoutCart;

//   /// 🧠 Estado en memoria de los ítems actuales del carrito
//   final List<CartItemEntity> _currentItems = [];

//   CartBloc({
//     required this.addToCart,
//     required this.updateCartQuantity,
//     required this.removeFromCart,
//     required this.checkoutCart,
//   }) : super(CartInitial()) {
//     on<LoadCartEvent>(_onLoadCart);
//     on<AddItemToCartEvent>(_onAddItem);
//     on<UpdateCartItemEvent>(_onUpdateItem);
//     on<RemoveCartItemEvent>(_onRemoveItem);
//     on<CheckoutCartEvent>(_onCheckout);
//   }

//   /// 🧭 Cargar carrito actual (desde memoria)
//   Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
//     emit(CartLoaded(List.from(_currentItems), _calculateTotal()));
//   }

//   /// ➕ Agregar producto al carrito
//   Future<void> _onAddItem(AddItemToCartEvent event, Emitter<CartState> emit) async {
//     try {
//       // Actualizamos la fuente (por si querés mantener validaciones)
//       await addToCart.call(event.product, qty: event.qty);

//       // Buscamos si ya existe en el carrito
//       final index = _currentItems.indexWhere((i) => i.product.id == event.product.id);
//       if (index != -1) {
//         final existing = _currentItems[index];
//         final newQty = existing.quantity + event.qty;
//         if (newQty <= event.product.quantity) {
//           _currentItems[index] = existing.copyWith(quantity: newQty);
//         }
//       } else {
//         _currentItems.add(CartItemEntity(product: event.product, quantity: event.qty));
//       }

//       emit(CartLoaded(List.from(_currentItems), _calculateTotal()));
//     } catch (e) {
//       emit(CartError('Error al agregar al carrito: $e'));
//     }
//   }

//   /// 🔄 Actualizar cantidad de un ítem
//   Future<void> _onUpdateItem(UpdateCartItemEvent event, Emitter<CartState> emit) async {
//     try {
//       await updateCartQuantity.call(event.productId, event.qty);

//       final index = _currentItems.indexWhere((i) => i.product.id == event.productId);
//       if (index != -1) {
//         if (event.qty == 0) {
//           _currentItems.removeAt(index);
//         } else {
//           _currentItems[index] = _currentItems[index].copyWith(quantity: event.qty);
//         }
//       }

//       emit(CartLoaded(List.from(_currentItems), _calculateTotal()));
//     } catch (e) {
//       emit(CartError('Error al actualizar cantidad: $e'));
//     }
//   }

//   /// 🗑️ Eliminar producto del carrito
//   Future<void> _onRemoveItem(RemoveCartItemEvent event, Emitter<CartState> emit) async {
//     try {
//       await removeFromCart.call(event.productId);
//       _currentItems.removeWhere((i) => i.product.id == event.productId);
//       emit(CartLoaded(List.from(_currentItems), _calculateTotal()));
//     } catch (e) {
//       emit(CartError('Error al eliminar producto: $e'));
//     }
//   }

//   /// 💰 Finalizar venta (checkout)
//   Future<void> _onCheckout(CheckoutCartEvent event, Emitter<CartState> emit) async {
//     emit(CartLoading());
//     try {
//       final summary = await checkoutCart.call(event.authorId);
//       _currentItems.clear();
//       emit(CartCheckoutSuccess(summary));
//     } catch (e) {
//       emit(CartError('Error al procesar el pago: $e'));
//     }
//   }

//   /// 🧮 Calcular total del carrito
//   double _calculateTotal() {
//     return _currentItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
//   }
// }

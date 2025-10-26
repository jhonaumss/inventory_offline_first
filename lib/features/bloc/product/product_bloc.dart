import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/usecases/product/get_products.dart';
import 'package:inventory_onffline_first/domain/usecases/product/create_product.dart';
import 'package:inventory_onffline_first/domain/usecases/product/update_product.dart';
import 'package:inventory_onffline_first/domain/usecases/product/delete_product.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  final AddProduct addProduct;
  final UpdateProduct updateProduct;
  final DeleteProduct deleteProduct;

  ProductBloc({
    required this.getProducts,
    required this.addProduct,
    required this.updateProduct,
    required this.deleteProduct,
  }) : super(ProductInitial()) {
    // 🔹 Registrar los handlers de eventos
    on<LoadProductsEvent>(_onLoadProducts);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<ClearProductsEvent>(_onClearProducts);
  }

  /// Carga productos según el rol del usuario autenticado
  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final storeId = event.storeId;
      final warehouseId = event.warehouseId;

      final products = await getProducts.call(
        storeId: storeId,
        warehouseId: warehouseId,
      );

      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError('Error al cargar productos: $e'));
    }
  }

  /// Agregar producto
  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await addProduct.call(event.product);
      add(LoadProductsEvent());
    } catch (e) {
      emit(ProductError('Error al agregar producto: $e'));
    }
  }

  /// Actualizar producto
  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await updateProduct.call(event.product, true);
      add(LoadProductsEvent());
    } catch (e) {
      emit(ProductError('Error al actualizar producto: $e'));
    }
  }

  /// Eliminar producto
  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await deleteProduct.call(event.id);
      add(LoadProductsEvent());
    } catch (e) {
      emit(ProductError('Error al eliminar producto: $e'));
    }
  }

  /// Limpiar productos (al cerrar sesión)
  void _onClearProducts(ClearProductsEvent event, Emitter<ProductState> emit) {
    emit(ProductInitial());
  }

  @override
  Future<void> close() {
    return super.close();
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/product/create_product.dart';
import 'package:inventory_onffline_first/domain/usecases/product/get_products.dart';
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
    on<LoadProducts>(_onLoad);
    on<AddProductEvent>(_onAdd);
    on<UpdateProductEvent>(_onUpdate);
    on<DeleteProductEvent>(_onDelete);
  }

  Future<void> _onLoad(LoadProducts event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final products = await getProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onAdd(AddProductEvent event, Emitter<ProductState> emit) async {
    await addProduct(event.product);
    add(LoadProducts());
  }

  Future<void> _onUpdate(
    UpdateProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    await updateProduct(event.product);
    add(LoadProducts());
  }

  Future<void> _onDelete(
    DeleteProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    await deleteProduct(event.id);
    add(LoadProducts());
  }
}

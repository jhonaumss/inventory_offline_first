part of 'product_bloc.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar productos según el usuario actual (manejado por el ProductBloc)
class LoadProductsEvent extends ProductEvent {
  final int? storeId;
  final int? warehouseId;

  const LoadProductsEvent({this.storeId, this.warehouseId});

  @override
  List<Object?> get props => [storeId, warehouseId];
}

/// Agregar un nuevo producto
class AddProductEvent extends ProductEvent {
  final ProductEntity product;
  const AddProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

/// Actualizar producto existente
class UpdateProductEvent extends ProductEvent {
  final ProductEntity product;
  const UpdateProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

/// Eliminar producto
class DeleteProductEvent extends ProductEvent {
  final int id;
  const DeleteProductEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// Limpiar lista de productos (por ejemplo, al cerrar sesión)
class ClearProductsEvent extends ProductEvent {}

/// Actualizar manualmente el usuario actual (opcional)
class UpdateCurrentUserEvent extends ProductEvent {
  final UserEntity user;
  const UpdateCurrentUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

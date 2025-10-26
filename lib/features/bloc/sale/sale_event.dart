part of 'sale_bloc.dart';

abstract class SaleEvent extends Equatable {
  const SaleEvent();

  @override
  List<Object?> get props => [];
}

class CreateSaleEvent extends SaleEvent {
  final SaleEntity sale;
  const CreateSaleEvent(this.sale);

  @override
  List<Object?> get props => [sale];
}

class LoadSalesEvent extends SaleEvent {
  final int? storeId;
  final int? warehouseId;
  final String? authorId;
  const LoadSalesEvent({this.storeId, this.warehouseId, this.authorId});
  @override
  List<Object?> get props => [storeId, warehouseId, authorId];
}

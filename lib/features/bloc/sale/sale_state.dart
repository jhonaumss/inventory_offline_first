part of 'sale_bloc.dart';

abstract class SaleState extends Equatable {
  const SaleState();

  @override
  List<Object?> get props => [];
}

class SaleInitial extends SaleState {}

class SaleLoading extends SaleState {}

class SaleLoaded extends SaleState {
  final List<SaleEntity> sales;
  const SaleLoaded(this.sales);

  @override
  List<Object?> get props => [sales];
}

class SaleSuccess extends SaleState {
  final String message;
  final SaleEntity sale;

  const SaleSuccess(this.message, this.sale);

  @override
  List<Object?> get props => [message, sale];
}

class SaleError extends SaleState {
  final String message;
  const SaleError(this.message);

  @override
  List<Object?> get props => [message];
}

part of 'warehouse_bloc.dart';

abstract class WarehouseEvent extends Equatable {
  const WarehouseEvent();

  @override
  List<Object?> get props => [];
}

class LoadWarehouses extends WarehouseEvent {}

class AddWarehouseEvent extends WarehouseEvent {
  final WarehouseEntity warehouse;
  const AddWarehouseEvent(this.warehouse);

  @override
  List<Object?> get props => [warehouse];
}

class UpdateWarehouseEvent extends WarehouseEvent {
  final WarehouseEntity warehouse;
  const UpdateWarehouseEvent(this.warehouse);

  @override
  List<Object?> get props => [warehouse];
}

class DeleteWarehouseEvent extends WarehouseEvent {
  final int id;
  const DeleteWarehouseEvent(this.id);

  @override
  List<Object?> get props => [id];
}

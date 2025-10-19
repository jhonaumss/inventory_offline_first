import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/create_warehouse.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/get_warehouses.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/update_warehouse.dart';
import 'package:inventory_onffline_first/domain/usecases/warehouse/delete_warehouse.dart';

part 'warehouse_event.dart';
part 'warehouse_state.dart';

class WarehouseBloc extends Bloc<WarehouseEvent, WarehouseState> {
  final GetWarehouses getWarehouses;
  final AddWarehouse addWarehouse;
  final UpdateWarehouse updateWarehouse;
  final DeleteWarehouse deleteWarehouse;

  WarehouseBloc({
    required this.getWarehouses,
    required this.addWarehouse,
    required this.updateWarehouse,
    required this.deleteWarehouse,
  }) : super(WarehouseInitial()) {
    on<LoadWarehouses>(_onLoad);
    on<AddWarehouseEvent>(_onAdd);
    on<UpdateWarehouseEvent>(_onUpdate);
    on<DeleteWarehouseEvent>(_onDelete);
  }

  Future<void> _onLoad(
    LoadWarehouses event,
    Emitter<WarehouseState> emit,
  ) async {
    emit(WarehouseLoading());
    try {
      final warehouses = await getWarehouses();
      emit(WarehouseLoaded(warehouses));
    } catch (e) {
      emit(WarehouseError(e.toString()));
    }
  }

  Future<void> _onAdd(
    AddWarehouseEvent event,
    Emitter<WarehouseState> emit,
  ) async {
    await addWarehouse(event.warehouse);
    add(LoadWarehouses());
  }

  Future<void> _onUpdate(
    UpdateWarehouseEvent event,
    Emitter<WarehouseState> emit,
  ) async {
    await updateWarehouse(event.warehouse);
    add(LoadWarehouses());
  }

  Future<void> _onDelete(
    DeleteWarehouseEvent event,
    Emitter<WarehouseState> emit,
  ) async {
    await deleteWarehouse(event.id);
    add(LoadWarehouses());
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/store/create_store.dart';
import 'package:inventory_onffline_first/domain/usecases/store/delete_store.dart';
import 'package:inventory_onffline_first/domain/usecases/store/get_stores.dart';
import 'package:inventory_onffline_first/domain/usecases/store/update_store.dart';

part 'store_event.dart';
part 'store_state.dart';

class StoreBloc extends Bloc<StoreEvent, StoreState> {
  final GetStores getStores;
  final AddStore addStore;
  final UpdateStore updateStore;
  final DeleteStore deleteStore;

  StoreBloc({
    required this.getStores,
    required this.addStore,
    required this.updateStore,
    required this.deleteStore,
  }) : super(StoreInitial()) {
    on<LoadStores>(_onLoad);
    on<AddStoreEvent>(_onAdd);
    on<UpdateStoreEvent>(_onUpdate);
    on<DeleteStoreEvent>(_onDelete);
  }

  Future<void> _onLoad(
    LoadStores event,
    Emitter<StoreState> emit,
  ) async {
    emit(StoreLoading());
    try {
      final warehouses = await getStores();
      emit(StoreLoaded(warehouses));
    } catch (e) {
      emit(StoreError(e.toString()));
    }
  }

  Future<void> _onAdd(
    AddStoreEvent event,
    Emitter<StoreState> emit,
  ) async {
    await addStore(event.store);
    add(LoadStores());
  }

  Future<void> _onUpdate(
    UpdateStoreEvent event,
    Emitter<StoreState> emit,
  ) async {
    await updateStore(event.store);
    add(LoadStores());
  }

  Future<void> _onDelete(
    DeleteStoreEvent event,
    Emitter<StoreState> emit,
  ) async {
    await deleteStore(event.id);
    add(LoadStores());
  }
}

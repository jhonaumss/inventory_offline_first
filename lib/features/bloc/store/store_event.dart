part of 'store_bloc.dart';

abstract class StoreEvent extends Equatable {
  const StoreEvent();

  @override
  List<Object?> get props => [];
}

class LoadStores extends StoreEvent {}

class AddStoreEvent extends StoreEvent {
  final StoreEntity store;
  const AddStoreEvent(this.store);

  @override
  List<Object?> get props => [store];
}

class UpdateStoreEvent extends StoreEvent {
  final StoreEntity store;
  const UpdateStoreEvent(this.store);

  @override
  List<Object?> get props => [store];
}

class DeleteStoreEvent extends StoreEvent {
  final int id;
  const DeleteStoreEvent(this.id);

  @override
  List<Object?> get props => [id];
}

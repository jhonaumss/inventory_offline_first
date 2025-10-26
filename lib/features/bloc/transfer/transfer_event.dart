
part of 'transfer_bloc.dart';

abstract class TransferEvent extends Equatable {
  const TransferEvent();

  @override
  List<Object?> get props => [];
}

/// 🔹 Cargar transferencias con filtros opcionales
class LoadTransfersEvent extends TransferEvent {
  final int? storeId;
  final int? warehouseId;

  const LoadTransfersEvent({this.storeId, this.warehouseId});

  @override
  List<Object?> get props => [storeId, warehouseId];
}

/// 🔹 Crear una nueva transferencia
class CreateTransferEvent extends TransferEvent {
  final TransferEntity transfer;
  const CreateTransferEvent(this.transfer);

  @override
  List<Object?> get props => [transfer];
}

/// 🔹 Sincronizar transferencias pendientes (opcional)
class SyncTransfersEvent extends TransferEvent {}

/// 🔹 Limpiar transferencias (por ejemplo al cerrar sesión)
class ClearTransfersEvent extends TransferEvent {}
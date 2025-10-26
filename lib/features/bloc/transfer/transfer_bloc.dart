import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/transfer/create_transfer.dart';
import 'package:inventory_onffline_first/domain/usecases/transfer/get_transfers.dart';

part 'transfer_event.dart';
part 'transfer_state.dart';

class TransferBloc extends Bloc<TransferEvent, TransferState> {
  final CreateTransfer createTransfer;
  final GetTransfers getTransfers;

  TransferBloc({required this.createTransfer, required this.getTransfers})
      : super(TransferInitial()) {
    on<CreateTransferEvent>(_onCreateTransfer);
    on<LoadTransfersEvent>(_onLoadTransfers);
  }

  Future<void> _onCreateTransfer(
      CreateTransferEvent event, Emitter<TransferState> emit) async {
    emit(TransferLoading());
    try {
      await createTransfer(event.transfer);
      emit(TransferCreated());
    } catch (e) {
      emit(TransferError('Error al crear transferencia: $e'));
    }
  }

  Future<void> _onLoadTransfers(
  LoadTransfersEvent event,
  Emitter<TransferState> emit,
) async {
  emit(TransferLoading());
  try {
    final transfers = await getTransfers.call(
      storeId: event.storeId,
      warehouseId: event.warehouseId,
    );
    emit(TransferLoaded(transfers));
  } catch (e) {
    emit(TransferError('Error al cargar transferencias: $e'));
  }
}
}

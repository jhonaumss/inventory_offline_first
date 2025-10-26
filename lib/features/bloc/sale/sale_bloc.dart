import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/domain/usecases/sale/create_sale.dart';
import 'package:inventory_onffline_first/domain/usecases/sale/get_sales.dart';

part 'sale_event.dart';
part 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final CreateSale createSale;
  final GetSales getSales;

  SaleBloc({
    required this.createSale,
    required this.getSales,
  }) : super(SaleInitial()) {
    on<CreateSaleEvent>(_onCreateSale);
    on<LoadSalesEvent>(_onLoadSales);
  }

  Future<void> _onCreateSale(
    CreateSaleEvent event,
    Emitter<SaleState> emit,
  ) async {
    try {
      emit(SaleLoading());
      await createSale.call(event.sale);
      emit(SaleSuccess('Venta registrada correctamente', event.sale));
    } catch (e) {
      emit(SaleError('Error al crear venta: $e'));
    }
  }

  Future<void> _onLoadSales(
    LoadSalesEvent event,
    Emitter<SaleState> emit,
  ) async {
    try {
      emit(SaleLoading());
      final sales = await getSales.call(
        storeId: event.storeId,
        warehouseId: event.warehouseId,
        authorId: event.authorId,
      );
      emit(SaleLoaded(sales));
    } catch (e) {
      emit(SaleError('Error al cargar ventas: $e'));
    }
  }
}

import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/sale_repository.dart';

class GetSales {
  final SaleRepository repository;
  GetSales(this.repository);

  Future<List<SaleEntity>> call({
    int? storeId,
    int? warehouseId,
    String? authorId,
  }) {
    return repository.getSales(
      storeId: storeId,
      warehouseId: warehouseId,
      authorId: authorId,
    );
  }
}

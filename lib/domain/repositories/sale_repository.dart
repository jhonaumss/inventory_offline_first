import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';

abstract class SaleRepository {
  Future<void> createSale(SaleEntity sale);
  Future<List<SaleEntity>> getSales({
    String? authorId,
    int? storeId,
    int? warehouseId,
  });
}

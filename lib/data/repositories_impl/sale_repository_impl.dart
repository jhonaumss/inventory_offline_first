import 'package:inventory_onffline_first/data/datasources/local/sale_local_datasource.dart';
import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/sale_repository.dart';

class SaleRepositoryImpl implements SaleRepository {
  final SaleLocalDataSource local;

  SaleRepositoryImpl(this.local);

  @override
  Future<void> createSale(SaleEntity sale) => local.saveSale(sale);

  @override
  Future<List<SaleEntity>> getSales({
    String? authorId,
    int? storeId,
    int? warehouseId,
  }) =>
      local.getSales(
        authorId: authorId,
        storeId: storeId,
        warehouseId: warehouseId,
      );
}

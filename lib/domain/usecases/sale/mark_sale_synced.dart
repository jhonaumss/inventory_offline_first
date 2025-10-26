import 'package:inventory_onffline_first/domain/repositories/sale_repository.dart';

class MarkSaleSynced {
  final SaleRepository repository;
  MarkSaleSynced(this.repository);

  Future<void> call(String saleId) => repository.markAsSynced(saleId);
}

import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/sale_repository.dart';

class CreateSale {
  final SaleRepository repository;
  CreateSale(this.repository);

  Future<void> call(SaleEntity sale) => repository.createSale(sale);
}

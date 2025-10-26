import 'package:inventory_onffline_first/domain/repositories/cart_repository.dart';

class GetCartTotal {
  final CartRepository repository;
  GetCartTotal(this.repository);

  Future<double> call() => repository.getTotal();
}

import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/inventory_repository.dart';

class CreateTransfer {
  final InventoryRepository repo;
  CreateTransfer(this.repo);

  Future<void> call(TransferEntity transfer) async {
    await repo.createTransfer(transfer);
  }
}

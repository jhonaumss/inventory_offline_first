import 'package:inventory_onffline_first/data/models/sale_model.dart';
import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:isar/isar.dart';

class SaleLocalDataSource {
  final IsarService isarService;

  SaleLocalDataSource(this.isarService);

  Future<void> saveSale(SaleEntity sale) async {
    final model = SaleModel.fromEntity(sale);
    //await isarService.isar.writeTxn(() async {
    await isarService.isar.saleModels.put(model);
    //});
  }

  Future<List<SaleEntity>> getSales({
    String? authorId,
    int? storeId,
    int? warehouseId,
  }) async {
    // final query = isarService.isar.saleModels.filter();

    // if (authorId != null) query.authorIdEqualTo(authorId);
    // if (storeId != null) query.storeIdEqualTo(storeId);
    // if (warehouseId != null) query.warehouseIdEqualTo(warehouseId);

    // final list = await query.sortByCreatedAtDesc().findAll();
    // return list.map((e) => e.toEntity()).toList();
    final isar = isarService.isar;
    final qb = isar.saleModels;

    final list = await qb
        .filter()
        .optional(authorId != null, (q) => q.authorIdEqualTo(authorId!))
        .optional(storeId != null, (q) => q.storeIdEqualTo(storeId!))
        .optional(
          warehouseId != null,
          (q) => q.warehouseIdEqualTo(warehouseId!),
        )
        .findAll();

    // Ordenar manualmente si el generador no creó sortByCreatedAtDesc()
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return list.map((e) => e.toEntity()).toList();
  }

  Future<void> clearAll() async {
    await isarService.isar.writeTxn(() async {
      await isarService.isar.saleModels.clear();
    });
  }
}

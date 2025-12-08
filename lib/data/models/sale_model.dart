import 'package:isar/isar.dart';
import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';

part 'sale_model.g.dart';

@collection
class SaleModel {
  Id? id = Isar.autoIncrement;

  late int productId;
  late String productName;
  late double price;
  late int quantity;
  late double total;
  late DateTime createdAt;
  late String authorId;
  late String customerId;
  late String customerName;
  int? storeId;
  int? warehouseId;


  SaleEntity toEntity() => SaleEntity(
        id: id,
        productId: productId,
        productName: productName,
        price: price,
        quantity: quantity,
        total:  total,
        createdAt: createdAt,
        authorId: authorId,
        storeId: storeId,
        warehouseId: warehouseId,
        customerId: customerId,
        customerName: customerName,
      );

  static SaleModel fromEntity(SaleEntity entity) {
    final model = SaleModel()
      ..productId = entity.productId
      ..productName = entity.productName
      ..price = entity.price
      ..quantity = entity.quantity
      ..total = entity.total
      ..createdAt = entity.createdAt
      ..authorId = entity.authorId
      ..storeId = entity.storeId
      ..warehouseId = entity.warehouseId
      ..customerId = entity.customerId ?? ''
      ..customerName = entity.customerName ?? '';
    if (entity.id != null) model.id = entity.id!;
    return model;
  }
}

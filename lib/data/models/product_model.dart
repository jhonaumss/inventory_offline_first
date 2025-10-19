import 'package:isar/isar.dart';
import '../../domain/entities/product_entity.dart';

part 'product_model.g.dart';

@collection
class ProductModel {
  Id id = Isar.autoIncrement;
  late String name;
  late String category;
  late int quantity;
  late double price;
  late String imageUrl;
  int? storeId;
  int? warehouseId;

  ProductEntity toEntity() => ProductEntity(
        id: id,
        name: name,
        category: category,
        quantity: quantity,
        price: price,
        imageUrl: imageUrl,
        storeId: storeId,
        warehouseId: warehouseId,
      );

  static ProductModel fromEntity(ProductEntity entity) {
    final model = ProductModel()
      ..name = entity.name
      ..category = entity.category
      ..quantity = entity.quantity
      ..price = entity.price
      ..imageUrl = entity.imageUrl
      ..storeId = entity.storeId
      ..warehouseId = entity.warehouseId;
    if (entity.id != null) model.id = entity.id!;
    return model;
  }
}

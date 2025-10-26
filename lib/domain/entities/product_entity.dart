import 'package:inventory_onffline_first/data/models/product_model.dart';
import 'package:isar/isar.dart';

class ProductEntity {
  final int? id; // autoincrement Isar
  final String name;
  final String category;
  final int quantity;
  final double price;
  final String imageUrl;
  final int? storeId; // si pertenece a tienda
  final int? warehouseId; // si pertenece a almacén

  ProductEntity({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    this.storeId,
    this.warehouseId,
  });
  ProductEntity copyWith({
    int? id,
    String? name,
    String? category,
    int? quantity,
    double? price,
    String? imageUrl,
    int? storeId,
    int? warehouseId,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      storeId: storeId ?? this.storeId,
      warehouseId: warehouseId ?? this.warehouseId,
    );
  }

  ProductModel toModel() {
    return ProductModel()
      ..id = id ?? Isar.autoIncrement
      ..name = name
      ..category = category
      ..quantity = quantity
      ..price = price
      ..imageUrl = imageUrl
      ..storeId = storeId
      ..warehouseId = warehouseId;
  }
}

class ProductEntity {
  final int? id;               // autoincrement Isar
  final String name;
  final String category;
  final int quantity;
  final double price;
  final String imageUrl;
  final int? storeId;          // si pertenece a tienda
  final int? warehouseId;      // si pertenece a almacén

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
}

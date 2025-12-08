import 'package:equatable/equatable.dart';

class SaleEntity extends Equatable {
  final int? id;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final double total;
  final DateTime createdAt;
  final String authorId;
  final int? storeId;
  final int? warehouseId;
  final String? customerId;
  final String? customerName;

  const SaleEntity({
    this.id,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.total,
    required this.createdAt,
    required this.authorId,
    required this.customerId,
    required this.customerName,
    this.storeId,
    this.warehouseId,
  });

  @override
  List<Object?> get props =>
      [id, productId, productName, price, quantity, total, createdAt, authorId, customerId, customerName];
}

import 'package:isar/isar.dart';
import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';

part 'transfer_model.g.dart';

@collection
class TransferModel {
  Id idIsar = Isar.autoIncrement;

  late String transferId;
  late int productId;
  late String productName;
  late int quantity;
  late String fromLocationType;
  late int fromLocationId;
  late String toLocationType;
  late int toLocationId;
  late String authorId;
  late DateTime createdAt;
  late String status;

  TransferEntity toEntity() => TransferEntity(
        id: transferId,
        productId: productId,
        productName: productName,
        quantity: quantity,
        fromLocationType: fromLocationType,
        fromLocationId: fromLocationId,
        toLocationType: toLocationType,
        toLocationId: toLocationId,
        authorId: authorId,
        createdAt: createdAt,
        status: status,
      );

  static TransferModel fromEntity(TransferEntity e) {
    final m = TransferModel()
      ..transferId = e.id
      ..productId = e.productId
      ..productName = e.productName
      ..quantity = e.quantity
      ..fromLocationType = e.fromLocationType
      ..fromLocationId = e.fromLocationId
      ..toLocationType = e.toLocationType
      ..toLocationId = e.toLocationId
      ..authorId = e.authorId
      ..createdAt = e.createdAt
      ..status = e.status;
    return m;
  }
}

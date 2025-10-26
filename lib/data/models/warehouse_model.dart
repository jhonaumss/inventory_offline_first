import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:isar/isar.dart';

part 'warehouse_model.g.dart';

@collection
class WarehouseModel {
  Id id = Isar.autoIncrement;
  late String name;
  late String location;
  late String phone;
  late DateTime createdAt;

  // Conversiones
  WarehouseEntity toEntity() => WarehouseEntity(
    id: id,
    name: name,
    location: location,
    phone: phone,
    createdAt: createdAt,
  );

  static WarehouseModel fromEntity(WarehouseEntity entity) {
    final model = WarehouseModel()
      ..id = entity.id ?? Isar.autoIncrement
      ..name = entity.name
      ..location = entity.location
      ..phone = entity.phone!
      ..createdAt = entity.createdAt!;
    return model;
  }
}

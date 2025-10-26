import 'package:isar/isar.dart';
import '../../domain/entities/store_entity.dart';

part 'store_model.g.dart';

@collection
class StoreModel {
  Id id = Isar.autoIncrement;
  late String name;
  late String location;
  late String phone;
  late DateTime createdAt;

  // Conversiones
  StoreEntity toEntity() => StoreEntity(
    id: id,
    name: name,
    location: location,
    phone: phone,
    createdAt: createdAt,
  );

  static StoreModel fromEntity(StoreEntity entity) {
    final model = StoreModel()
      ..id = entity.id ?? Isar.autoIncrement
      ..name = entity.name
      ..location = entity.location
      ..phone = entity.phone!
      ..createdAt = entity.createdAt!;
    return model;
  }
}

class StoreEntity {
  final int? id;
  final String name;
  final String location;
  final String? phone;
  final DateTime? createdAt;

  StoreEntity({
    this.id,
    required this.name,
    required this.location,
    this.phone,
    this.createdAt,
  });
}

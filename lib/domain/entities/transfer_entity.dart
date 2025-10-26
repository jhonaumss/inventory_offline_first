class TransferEntity {
  final String id; // UUID
  final int productId;
  final String productName;
  final int quantity;

  final String fromLocationType; // 'store' | 'warehouse'
  final int fromLocationId;
  final String toLocationType; // 'store' | 'warehouse'
  final int toLocationId;

  final String authorId;
  final DateTime createdAt;
  final String status; // 'pending' | 'synced' | 'failed'

  const TransferEntity({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.fromLocationType,
    required this.fromLocationId,
    required this.toLocationType,
    required this.toLocationId,
    required this.authorId,
    required this.createdAt,
    this.status = 'pending',
  });

  TransferEntity copyWith({
    String? id,
    int? productId,
    String? productName,
    int? quantity,
    String? fromLocationType,
    int? fromLocationId,
    String? toLocationType,
    int? toLocationId,
    String? authorId,
    DateTime? createdAt,
    String? status,
  }) {
    return TransferEntity(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      fromLocationType: fromLocationType ?? this.fromLocationType,
      fromLocationId: fromLocationId ?? this.fromLocationId,
      toLocationType: toLocationType ?? this.toLocationType,
      toLocationId: toLocationId ?? this.toLocationId,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'fromLocationType': fromLocationType,
        'fromLocationId': fromLocationId,
        'toLocationType': toLocationType,
        'toLocationId': toLocationId,
        'authorId': authorId,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
      };

  factory TransferEntity.fromMap(Map<String, dynamic> map) => TransferEntity(
        id: map['id'] ?? '',
        productId: map['productId'] ?? 0,
        productName: map['productName'] ?? '',
        quantity: map['quantity'] ?? 0,
        fromLocationType: map['fromLocationType'] ?? '',
        fromLocationId: map['fromLocationId'] ?? 0,
        toLocationType: map['toLocationType'] ?? '',
        toLocationId: map['toLocationId'] ?? 0,
        authorId: map['authorId'] ?? '',
        createdAt:
            DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        status: map['status'] ?? 'pending',
      );
}

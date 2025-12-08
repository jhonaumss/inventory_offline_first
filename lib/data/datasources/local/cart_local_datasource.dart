import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
import 'package:inventory_onffline_first/data/datasources/local/sale_local_datasource.dart';
import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';

class CartLocalDataSource {
  final IsarService isarService;
  final ProductRepository productRepository;

  // Carrito en memoria
  final Map<int, int> _cart = {};

  CartLocalDataSource({
    required this.isarService,
    required this.productRepository,
  });

  /// Retorna los items del carrito actual
  Future<List<CartItemEntity>> getItems() async {
    final products = await productRepository.getProducts();
    final items = <CartItemEntity>[];

    for (final entry in _cart.entries) {
      final product = products.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => throw Exception('Producto no encontrado'),
      );
      items.add(CartItemEntity(product: product, quantity: entry.value));
    }
    return items;
  }

  /// Agrega un producto con validaciones de stock
  Future<void> addToCart(ProductEntity product, {int qty = 1}) async {
    if (qty <= 0) throw Exception('Cantidad inválida');

    final products = await productRepository.getProducts();
    final found = products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => throw Exception('Producto no encontrado'),
    );

    final currentQty = _cart[found.id] ?? 0;
    final newQty = currentQty + qty;

    if (newQty > found.quantity) {
      throw Exception('Stock insuficiente (${found.quantity} disponibles)');
    }

    _cart[found.id!] = newQty;
  }

  /// Actualiza la cantidad de un producto en el carrito
  Future<void> updateQuantity(int productId, int qty) async {
    if (qty < 0) throw Exception('Cantidad inválida');

    final products = await productRepository.getProducts();
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => throw Exception('Producto no encontrado'),
    );

    if (qty > product.quantity) {
      throw Exception('Stock insuficiente para ${product.name}');
    }

    if (qty == 0) {
      _cart.remove(productId);
    } else {
      _cart[productId] = qty;
    }
  }

  /// Elimina un producto del carrito
  Future<void> removeFromCart(int productId) async {
    _cart.remove(productId);
  }

  /// Calcula el total actual del carrito
  Future<double> getTotal() async {
    final items = await getItems();
    return items.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  /// Procesa el checkout, actualizando stock en productos
  // Future<CheckoutSummary> checkout({required String authorId}) async {
  //   if (_cart.isEmpty) throw Exception('El carrito está vacío');

  //   final products = await productRepository.getProducts();
  //   final List<CheckoutSummaryItemEntity> soldItems = [];

  //   await isarService.isar.writeTxn(() async {
  //     for (final entry in _cart.entries) {
  //       final pid = entry.key;
  //       final qty = entry.value;

  //       final product = products.firstWhere(
  //         (p) => p.id == pid,
  //         orElse: () => throw Exception('Producto no encontrado'),
  //       );

  //       if (qty > product.quantity) {
  //         throw Exception('Stock insuficiente para ${product.name}');
  //       }

  //       // Actualiza el stock del producto
  //       final updated = product.copyWith(quantity: product.quantity - qty);
  //       await productRepository.updateProduct(updated, false);

  //       // Agrega al resumen
  //       soldItems.add(CheckoutSummaryItemEntity(product: product, quantity: qty));
  //     }
  //   });

  //   _cart.clear();

  //   final total = soldItems.fold(0.0, (sum, i) => sum + i.subtotal);
  //   return CheckoutSummary(
  //     items: soldItems,
  //     total: total,
  //     createdAt: DateTime.now(),
  //   );
  // }
  Future<CheckoutSummary> checkout({
    required String authorId,
    required CustomerInfo customerInfo,
  }) async {
    if (_cart.isEmpty) throw Exception('El carrito está vacío');

    final products = await productRepository.getProducts();
    final List<CheckoutSummaryItemEntity> soldItems = [];

    await isarService.isar.writeTxn(() async {
      for (final entry in _cart.entries) {
        final pid = entry.key;
        final qty = entry.value;

        final product = products.firstWhere(
          (p) => p.id == pid,
          orElse: () => throw Exception('Producto no encontrado'),
        );

        if (qty > product.quantity) {
          throw Exception('Stock insuficiente para ${product.name}');
        }

        // Actualiza stock
        final updated = product.copyWith(quantity: product.quantity - qty);
        await productRepository.updateProduct(updated, false);

        // Guarda la venta
        final sale = SaleEntity(
          productId: product.id!,
          productName: product.name,
          price: product.price,
          quantity: qty,
          total: product.price * qty,
          createdAt: DateTime.now(),
          authorId: authorId,
          storeId: product.storeId,
          warehouseId: product.warehouseId,
          customerId: customerInfo.ciNIT,
          customerName: customerInfo.fullName,
        );

        final saleRepo = SaleLocalDataSource(isarService);
        await saleRepo.saveSale(sale);

        soldItems.add(
          CheckoutSummaryItemEntity(product: product, quantity: qty),
        );
      }
    });

    _cart.clear();

    final total = soldItems.fold(0.0, (sum, i) => sum + i.subtotal);
    return CheckoutSummary(
      items: soldItems,
      total: total,
      createdAt: DateTime.now(),
      customerInfo: customerInfo,
    );
  }
}
// import 'package:inventory_onffline_first/data/datasources/local/isar_service.dart';
// import 'package:inventory_onffline_first/domain/entities/cart_item_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
// import 'package:inventory_onffline_first/domain/repositories/product_repository.dart';

// class CartLocalDataSource {
//   // 🔹 Singleton
//   static final CartLocalDataSource _instance = CartLocalDataSource._internal(
//     isarService: null,
//     productRepository: null, // se inyectará luego
//   );

//   factory CartLocalDataSource({
//     required IsarService isarService,
//     required ProductRepository productRepository,
//   }) {
//     // Inyectar dependencias si no están asignadas
//     _instance.isarService ??= isarService;
//     _instance.productRepository ??= productRepository;
//     return _instance;
//   }

//   CartLocalDataSource._internal({
//     required this.isarService,
//     required this.productRepository,
//   });

//   // 🔹 Dependencias
//   IsarService? isarService;
//   ProductRepository? productRepository;

//   // 🛒 Estado del carrito en memoria compartido
//   final Map<int, int> _cart = {};

//   /// Retorna los items actuales del carrito
//   Future<List<CartItemEntity>> getItems() async {
//     final products = await productRepository!.getProducts();
//     return _cart.entries.map((entry) {
//       final product = products.firstWhere((p) => p.id == entry.key);
//       return CartItemEntity(product: product, quantity: entry.value);
//     }).toList();
//   }

//   /// Agrega un producto
//   Future<void> addToCart(ProductEntity product, {int qty = 1}) async {
//     if (qty <= 0) throw Exception('Cantidad inválida');

//     final products = await productRepository!.getProducts();
//     final found = products.firstWhere((p) => p.id == product.id);

//     final currentQty = _cart[found.id] ?? 0;
//     final newQty = currentQty + qty;

//     if (newQty > found.quantity) {
//       throw Exception('Stock insuficiente (${found.quantity} disponibles)');
//     }

//     _cart[found.id!] = newQty;
//   }

//   /// Actualiza cantidad
//   Future<void> updateQuantity(int productId, int qty) async {
//     if (qty < 0) throw Exception('Cantidad inválida');

//     final products = await productRepository!.getProducts();
//     final product = products.firstWhere((p) => p.id == productId);

//     if (qty > product.quantity) {
//       throw Exception('Stock insuficiente para ${product.name}');
//     }

//     if (qty == 0) {
//       _cart.remove(productId);
//     } else {
//       _cart[productId] = qty;
//     }
//   }

//   /// Elimina del carrito
//   Future<void> removeFromCart(int productId) async {
//     _cart.remove(productId);
//   }

//   /// Total del carrito
//   Future<double> getTotal() async {
//     final items = await getItems();
//     return items.fold<double>(0, (sum, item) => sum + item.subtotal);
//   }

//   /// Checkout con actualización de stock
//   Future<CheckoutSummary> checkout({required String authorId}) async {
//     if (_cart.isEmpty) throw Exception('El carrito está vacío');

//     final products = await productRepository!.getProducts();
//     final List<CheckoutSummaryItemEntity> soldItems = [];

//     await isarService!.isar.writeTxn(() async {
//       for (final entry in _cart.entries) {
//         final pid = entry.key;
//         final qty = entry.value;

//         final product = products.firstWhere((p) => p.id == pid);

//         if (qty > product.quantity) {
//           throw Exception('Stock insuficiente para ${product.name}');
//         }

//         final updated = product.copyWith(quantity: product.quantity - qty);
//         await productRepository!.updateProduct(updated);

//         soldItems.add(
//           CheckoutSummaryItemEntity(product: product, quantity: qty),
//         );
//       }
//     });

//     _cart.clear();

//     final total = soldItems.fold(0.0, (sum, i) => sum + i.subtotal);
//     return CheckoutSummary(
//       items: soldItems,
//       total: total,
//       createdAt: DateTime.now(),
//     );
//   }

//   /// Limpia todo el carrito (opcional)
//   void clearCart() => _cart.clear();
// }

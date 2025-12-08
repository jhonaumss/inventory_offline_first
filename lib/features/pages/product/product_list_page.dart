// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/user.dart';
// import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
// import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/cart/cart_bloc.dart';
// import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';
// import 'package:inventory_onffline_first/features/pages/product/product_form_page.dart';
// // import 'package:inventory_onffline_first/features/pages/transfer/transfer_page.dart';
// import 'package:inventory_onffline_first/features/widgets/confirmation_dialog.dart';

// class ProductListPage extends StatefulWidget {
//   const ProductListPage({super.key});

//   @override
//   State<ProductListPage> createState() => _ProductListPageState();
// }

// class _ProductListPageState extends State<ProductListPage> {
//   UserEntity? currentUser;
//   String selectedOrigin = 'global';
//   int? selectedStoreId;
//   int? selectedWarehouseId;
//   bool isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final authState = context.read<AuthBloc>().state;
//       if (authState is AuthAuthenticated) {
//         currentUser = authState.user;
//         context.read<ProductBloc>().add(
//           LoadProductsEvent(
//             storeId: currentUser?.storeId,
//             warehouseId: currentUser?.warehouseId,
//           ),
//         );
//       }
//       // 🔹 Si es admin, cargar tiendas y almacenes
//       if (currentUser?.role.toLowerCase() == 'administrador') {
//         context.read<StoreBloc>().add(LoadStores());
//         context.read<WarehouseBloc>().add(LoadWarehouses());
//       }
//       context.read<CartBloc>().add(LoadCartEvent());
//     });
//   }

//   void _applyFilter() {
//     int? storeId;
//     int? warehouseId;

//     if (selectedOrigin == 'store') {
//       storeId = selectedStoreId;
//     } else if (selectedOrigin == 'warehouse') {
//       warehouseId = selectedWarehouseId;
//     }

//     context.read<ProductBloc>().add(
//       LoadProductsEvent(storeId: storeId, warehouseId: warehouseId),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authState = context.watch<AuthBloc>().state;
//     currentUser = authState is AuthAuthenticated ? authState.user : null;
//     final role = currentUser?.role.toLowerCase();
//     final canManageProduct = role == 'administrador' || role == 'gerente';
//     final isSeller = role == 'vendedor';

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Productos'),
//         actions: [
//           BlocBuilder<CartBloc, CartState>(
//             builder: (context, state) {
//               int count = 0;
//               if (state is CartLoaded) {
//                 count = state.items.fold(0, (sum, e) => sum + e.quantity);
//               }

//               return isSeller
//                   ? Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.shopping_cart_outlined),
//                           onPressed: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => const CartPage(),
//                               ),
//                             );
//                           },
//                         ),
//                         if (count > 0)
//                           Positioned(
//                             right: 6,
//                             top: 8,
//                             child: Container(
//                               padding: const EdgeInsets.all(5),
//                               decoration: const BoxDecoration(
//                                 color: Colors.red,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Text(
//                                 '$count',
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                       ],
//                     )
//                   : const SizedBox.shrink();
//             },
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // 🔹 FILTROS PARA ADMIN
//           if (role == 'administrador')
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: BlocBuilder<StoreBloc, StoreState>(
//                 builder: (context, storeState) {
//                   final stores = storeState is StoreLoaded
//                       ? storeState.stores
//                       : <StoreEntity>[];

//                   return BlocBuilder<WarehouseBloc, WarehouseState>(
//                     builder: (context, warehouseState) {
//                       final warehouses = warehouseState is WarehouseLoaded
//                           ? warehouseState.warehouses
//                           : <WarehouseEntity>[];

//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           DropdownButtonFormField<String>(
//                             decoration: const InputDecoration(
//                               labelText: 'Origen de productos',
//                               border: OutlineInputBorder(),
//                             ),
//                             initialValue: selectedOrigin,
//                             items: const [
//                               DropdownMenuItem(
//                                 value: 'global',
//                                 child: Text('Global (todos)'),
//                               ),
//                               DropdownMenuItem(
//                                 value: 'store',
//                                 child: Text('Tienda'),
//                               ),
//                               // DropdownMenuItem(
//                               //   value: 'warehouse',
//                               //   child: Text('Almacén'),
//                               // ),
//                             ],
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedOrigin = value!;
//                                 selectedStoreId = null;
//                                 selectedWarehouseId = null;
//                               });
//                               _applyFilter();
//                             },
//                           ),
//                           const SizedBox(height: 10),
//                           if (selectedOrigin == 'store')
//                             DropdownButtonFormField<int>(
//                               decoration: const InputDecoration(
//                                 labelText: 'Selecciona una tienda',
//                                 border: OutlineInputBorder(),
//                               ),
//                               initialValue: selectedStoreId,
//                               items: stores
//                                   .map(
//                                     (store) => DropdownMenuItem<int>(
//                                       value: store.id,
//                                       child: Text(store.name),
//                                     ),
//                                   )
//                                   .toList(),
//                               onChanged: (value) {
//                                 setState(() => selectedStoreId = value);
//                                 _applyFilter();
//                               },
//                             ),
//                           if (selectedOrigin == 'warehouse')
//                             DropdownButtonFormField<int>(
//                               decoration: const InputDecoration(
//                                 labelText: 'Selecciona un almacén',
//                                 border: OutlineInputBorder(),
//                               ),
//                               initialValue: selectedWarehouseId,
//                               items: warehouses
//                                   .map(
//                                     (w) => DropdownMenuItem<int>(
//                                       value: w.id,
//                                       child: Text('${w.name} (${w.location})'),
//                                     ),
//                                   )
//                                   .toList(),
//                               onChanged: (value) {
//                                 setState(() => selectedWarehouseId = value);
//                                 _applyFilter();
//                               },
//                             ),
//                         ],
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),

//           // 🔹 LISTA DE PRODUCTOS
//           Expanded(
//             child: BlocBuilder<ProductBloc, ProductState>(
//               builder: (context, state) {
//                 if (state is ProductLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (state is ProductLoaded) {
//                   if (state.products.isEmpty) {
//                     return const Center(
//                       child: Text('No hay productos registrados.'),
//                     );
//                   }

//                   return ListView.builder(
//                     padding: const EdgeInsets.all(8),
//                     itemCount: state.products.length,
//                     itemBuilder: (_, i) {
//                       final p = state.products[i];
//                       return Card(
//                         elevation: 2,
//                         margin: const EdgeInsets.symmetric(
//                           vertical: 6,
//                           horizontal: 10,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: ListTile(
//                           // onTap: canManageProduct
//                           //     ? () {
//                           //         // 🔹 Navegar a la pantalla de transferencia
//                           //         Navigator.push(
//                           //           context,
//                           //           _slideTransition(TransferPage(product: p)),
//                           //         );
//                           //       }
//                           //     : null,
//                           leading: ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: p.imageUrl.isNotEmpty
//                                 ? CachedNetworkImage(
//                                     imageUrl: p.imageUrl,
//                                     placeholder: (_, __) =>
//                                         const CircularProgressIndicator(),
//                                     errorWidget: (_, __, ___) =>
//                                         const Icon(Icons.image_not_supported),
//                                     width: 60,
//                                     height: 60,
//                                     fit: BoxFit.cover,
//                                   )
//                                 : const Icon(Icons.inventory_2, size: 40),
//                           ),
//                           title: Text(
//                             p.name,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                           subtitle: Text(
//                             'Categoría: ${p.category}\nStock: ${p.quantity}\nPrecion:${p.price}\n'
//                             'Ubicación: ${p.storeId != null ? "Tienda ${p.storeId}" : "Almacén ${p.warehouseId}"}',
//                             style: const TextStyle(
//                               fontSize: 13,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           isThreeLine: true,
//                           trailing: canManageProduct
//                               ? Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.edit,
//                                         color: Colors.indigo,
//                                       ),
//                                       onPressed: () {
//                                         Navigator.push(
//                                           context,
//                                           _slideTransition(
//                                             ProductFormPage(product: p),
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.delete,
//                                         color: Colors.redAccent,
//                                       ),
//                                       onPressed: () async {
//                                         final confirm =
//                                             await showConfirmationDialog(
//                                               context,
//                                               'Eliminar producto',
//                                               '¿Deseas eliminar "${p.name}"?',
//                                             );
//                                         if (confirm == true) {
//                                           context.read<ProductBloc>().add(
//                                             DeleteProductEvent(p.id!),
//                                           );
//                                         }
//                                       },
//                                     ),
//                                   ],
//                                 )
//                               : IconButton(
//                                   icon: const Icon(
//                                     Icons.add_shopping_cart,
//                                     color: Colors.indigo,
//                                   ),
//                                   onPressed: p.quantity > 0
//                                       ? () {
//                                           context.read<CartBloc>().add(
//                                             AddItemToCartEvent(p),
//                                           );
//                                           context.read<CartBloc>().add(
//                                             LoadCartEvent(),
//                                           );
//                                           ScaffoldMessenger.of(
//                                             context,
//                                           ).showSnackBar(
//                                             SnackBar(
//                                               content: Text(
//                                                 '${p.name} Agregado al carrito',
//                                               ),
//                                               duration: const Duration(
//                                                 seconds: 1,
//                                               ),
//                                             ),
//                                           );
//                                         }
//                                       : null,
//                                 ),
//                         ),
//                       );
//                     },
//                   );
//                 } else if (state is ProductError) {
//                   return Center(child: Text('Error: ${state.message}'));
//                 }
//                 return const SizedBox.shrink();
//               },
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: canManageProduct
//           ? FloatingActionButton.extended(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   _slideTransition(const ProductFormPage()),
//                 );
//               },
//               icon: const Icon(Icons.add),
//               label: const Text('Nuevo producto'),
//             )
//           : null,
//     );
//   }

//   Route _slideTransition(Widget page) {
//     return PageRouteBuilder(
//       pageBuilder: (_, __, ___) => page,
//       transitionsBuilder: (_, animation, __, child) {
//         const begin = Offset(1.0, 0.0);
//         const end = Offset.zero;
//         final tween = Tween(
//           begin: begin,
//           end: end,
//         ).chain(CurveTween(curve: Curves.easeInOut));
//         return SlideTransition(position: animation.drive(tween), child: child);
//       },
//     );
//   }
// }
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/cart/cart_bloc.dart';
import 'package:inventory_onffline_first/features/pages/cart/cart_page.dart';
import 'package:inventory_onffline_first/features/pages/product/product_form_page.dart';
// import 'package:inventory_onffline_first/features/pages/transfer/transfer_page.dart';
import 'package:inventory_onffline_first/features/widgets/confirmation_dialog.dart';

// PDF packages
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  UserEntity? currentUser;
  String selectedOrigin = 'global';
  int? selectedStoreId;
  int? selectedWarehouseId;
  bool isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        currentUser = authState.user;
        context.read<ProductBloc>().add(
          LoadProductsEvent(
            storeId: currentUser?.storeId,
            warehouseId: currentUser?.warehouseId,
          ),
        );
      }
      // 🔹 Si es admin, cargar tiendas y almacenes
      if (currentUser?.role.toLowerCase() == 'administrador') {
        context.read<StoreBloc>().add(LoadStores());
        context.read<WarehouseBloc>().add(LoadWarehouses());
      }
      context.read<CartBloc>().add(LoadCartEvent());
    });
  }

  void _applyFilter() {
    int? storeId;
    int? warehouseId;

    if (selectedOrigin == 'store') {
      storeId = selectedStoreId;
    } else if (selectedOrigin == 'warehouse') {
      warehouseId = selectedWarehouseId;
    }

    context.read<ProductBloc>().add(
      LoadProductsEvent(storeId: storeId, warehouseId: warehouseId),
    );
  }

  // Helpers para resolver nombres (reutilizan la lógica que tengas en otros lugares)
  String _resolveStoreName(int? storeId, List<StoreEntity> stores) {
    if (storeId == null) return '-';
    return stores
        .firstWhere(
          (s) => s.id == storeId,
          orElse: () => StoreEntity(
            id: 0,
            name: 'Desconocido',
            location: '',
            phone: '123345678',
            createdAt: DateTime.now(),
          ),
        )
        .name;
  }

  String _resolveWarehouseName(
    int? warehouseId,
    List<WarehouseEntity> warehouses,
  ) {
    if (warehouseId == null) return '-';
    return warehouses
        .firstWhere(
          (w) => w.id == warehouseId,
          orElse: () => WarehouseEntity(
            id: 0,
            name: 'Desconocido',
            location: '',
            phone: '123345678',
            createdAt: DateTime.now(),
          ),
        )
        .name;
  }

  Future<void> _generateInventoryPdf() async {
    setState(() => isGeneratingPdf = true);

    try {
      final productState = context.read<ProductBloc>().state;
      if (productState is! ProductLoaded) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay productos para generar el inventario.'),
            ),
          );
        }
        return;
      }

      final storeState = context.read<StoreBloc>().state;
      final warehouseState = context.read<WarehouseBloc>().state;

      final stores = storeState is StoreLoaded
          ? storeState.stores
          : <StoreEntity>[];
      final warehouses = warehouseState is WarehouseLoaded
          ? warehouseState.warehouses
          : <WarehouseEntity>[];

      final products = productState.products;

      // Formatters
      final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
      final headerDateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

      // Construir documento PDF
      final pdf = pw.Document();

      // Headers de la tabla
      final headers = [
        'ID',
        'Nombre',
        'Categoría',
        'Stock',
        'Precio',
        'Ubicación',
      ];

      // Datos
      final data = products.map((p) {
        final location = p.storeId != null
            ? _resolveStoreName(p.storeId, stores)
            : _resolveWarehouseName(p.warehouseId, warehouses);
        final priceText = (p.price != null) ? currency.format(p.price) : '-';
        return [
          p.id?.toString() ?? '',
          p.name ?? '',
          p.category ?? '',
          (p.quantity != null) ? p.quantity.toString() : p.quantity.toString(),
          priceText,
          location,
        ];
      }).toList();

      // Totales
      final totalItemsCount = products.fold<int>(
        0,
        (acc, p) => acc + (p.quantity ?? 0),
      );
      final totalInventoryValue = products.fold<double>(
        0.0,
        (acc, p) => acc + ((p.price ?? 0.0) * (p.quantity ?? 0)),
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          build: (context) {
            return [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Inventario de Productos',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text('Generado por: ${currentUser?.username ?? '-'}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(headerDateFormatter.format(DateTime.now())),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Valor total: ${currency.format(totalInventoryValue)}',
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: headers,
                data: data,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellAlignment: pw.Alignment.centerLeft,
                columnWidths: {
                  0: const pw.FixedColumnWidth(28), // ID
                  1: const pw.FlexColumnWidth(3), // Nombre
                  2: const pw.FlexColumnWidth(2), // Categoría
                  3: const pw.FixedColumnWidth(40), // Stock
                  4: const pw.FixedColumnWidth(60), // Precio
                  5: const pw.FlexColumnWidth(2), // Ubicación
                },
                oddRowDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey50,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Número de registros: ${products.length}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Cantidad total: $totalItemsCount'),
                      pw.Text(
                        'Valor total: ${currency.format(totalInventoryValue)}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'inventario_$timestamp.pdf';

      // Compartir PDF (sheet nativo)
      await Printing.sharePdf(bytes: bytes, filename: filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Inventario PDF generado y compartido: $filename'),
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Error generando PDF de inventario: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al generar el PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    currentUser = authState is AuthAuthenticated ? authState.user : null;
    final role = currentUser?.role.toLowerCase();
    final canManageProduct = role == 'administrador' || role == 'gerente';
    final isSeller = role == 'vendedor';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              int count = 0;
              if (state is CartLoaded) {
                count = state.items.fold(0, (sum, e) => sum + e.quantity);
              }

              return isSeller
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shopping_cart_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartPage(),
                              ),
                            );
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            right: 6,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  : const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 FILTROS PARA ADMIN
          if (role == 'administrador')
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: BlocBuilder<StoreBloc, StoreState>(
                builder: (context, storeState) {
                  final stores = storeState is StoreLoaded
                      ? storeState.stores
                      : <StoreEntity>[];

                  return BlocBuilder<WarehouseBloc, WarehouseState>(
                    builder: (context, warehouseState) {
                      final warehouses = warehouseState is WarehouseLoaded
                          ? warehouseState.warehouses
                          : <WarehouseEntity>[];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Origen de productos',
                              border: OutlineInputBorder(),
                            ),
                            initialValue: selectedOrigin,
                            items: const [
                              DropdownMenuItem(
                                value: 'global',
                                child: Text('Global (todos)'),
                              ),
                              DropdownMenuItem(
                                value: 'store',
                                child: Text('Tienda'),
                              ),
                              // DropdownMenuItem(
                              //   value: 'warehouse',
                              //   child: Text('Almacén'),
                              // ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedOrigin = value!;
                                selectedStoreId = null;
                                selectedWarehouseId = null;
                              });
                              _applyFilter();
                            },
                          ),
                          const SizedBox(height: 10),
                          if (selectedOrigin == 'store')
                            DropdownButtonFormField<int>(
                              decoration: const InputDecoration(
                                labelText: 'Selecciona una tienda',
                                border: OutlineInputBorder(),
                              ),
                              initialValue: selectedStoreId,
                              items: stores
                                  .map(
                                    (store) => DropdownMenuItem<int>(
                                      value: store.id,
                                      child: Text(store.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => selectedStoreId = value);
                                _applyFilter();
                              },
                            ),
                          if (selectedOrigin == 'warehouse')
                            DropdownButtonFormField<int>(
                              decoration: const InputDecoration(
                                labelText: 'Selecciona un almacén',
                                border: OutlineInputBorder(),
                              ),
                              initialValue: selectedWarehouseId,
                              items: warehouses
                                  .map(
                                    (w) => DropdownMenuItem<int>(
                                      value: w.id,
                                      child: Text('${w.name} (${w.location})'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => selectedWarehouseId = value);
                                _applyFilter();
                              },
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

          // 🔹 LISTA DE PRODUCTOS
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ProductLoaded) {
                  if (state.products.isEmpty) {
                    return const Center(
                      child: Text('No hay productos registrados.'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: state.products.length,
                    itemBuilder: (_, i) {
                      final p = state.products[i];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: p.imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: p.imageUrl,
                                    placeholder: (_, __) =>
                                        const CircularProgressIndicator(),
                                    errorWidget: (_, __, ___) =>
                                        const Icon(Icons.image_not_supported),
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.inventory_2, size: 40),
                          ),
                          title: Text(
                            p.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Categoría: ${p.category}\nStock: ${p.quantity}\nPrecion: ${p.price}\n'
                            'Ubicación: ${p.storeId != null ? "Tienda ${p.storeId}" : "Almacén ${p.warehouseId}"}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          isThreeLine: true,
                          trailing: canManageProduct
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.indigo,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          _slideTransition(
                                            ProductFormPage(product: p),
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () async {
                                        final confirm =
                                            await showConfirmationDialog(
                                              context,
                                              'Eliminar producto',
                                              '¿Deseas eliminar "${p.name}"?',
                                            );
                                        if (confirm == true) {
                                          context.read<ProductBloc>().add(
                                            DeleteProductEvent(p.id!),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                )
                              : IconButton(
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    color: Colors.indigo,
                                  ),
                                  onPressed: p.quantity > 0
                                      ? () {
                                          context.read<CartBloc>().add(
                                            AddItemToCartEvent(p),
                                          );
                                          context.read<CartBloc>().add(
                                            LoadCartEvent(),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${p.name} Agregado al carrito',
                                              ),
                                              duration: const Duration(
                                                seconds: 1,
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                ),
                        ),
                      );
                    },
                  );
                } else if (state is ProductError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      // Si puede administrar, mostramos dos FABs: nuevo producto y generar PDF inventario
      floatingActionButton: canManageProduct
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.extended(
                  heroTag: 'add_product',
                  onPressed: () {
                    Navigator.push(
                      context,
                      _slideTransition(const ProductFormPage()),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo producto'),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.extended(
                  heroTag: 'pdf_inventory',
                  onPressed: isGeneratingPdf ? null : _generateInventoryPdf,
                  icon: isGeneratingPdf
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf),
                  label: isGeneratingPdf
                      ? const Text('Generando...')
                      : const Text('Exportar inventario'),
                ),
              ],
            )
          : null,
    );
  }

  Route _slideTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}

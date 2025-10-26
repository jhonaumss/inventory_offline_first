// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
// import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';

// class PaymentSuccessPage extends StatelessWidget {
//   final CheckoutSummary summary;

//   const PaymentSuccessPage({super.key, required this.summary});

//   void _reloadProducts(BuildContext context) {
//     // 🔹 Recargar lista de productos
//     context.read<ProductBloc>().add(LoadProductsEvent());
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
//     final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

//     return PopScope(
//       canPop: true, // permite el pop normal
//       onPopInvoked: (didPop) {
//         // Este callback se ejecuta al presionar el botón físico o el de AppBar
//         if (!didPop) {
//           _reloadProducts(context);
//           Navigator.pop(context);
//         } else {
//           _reloadProducts(context);
//         }
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Venta completada'),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () {
//               _reloadProducts(context);
//               Navigator.pop(context);
//             },
//           ),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               const Icon(Icons.check_circle, size: 80, color: Colors.green),
//               const SizedBox(height: 12),
//               Text(
//                 'Venta registrada correctamente',
//                 style: Theme.of(context).textTheme.titleLarge,
//               ),
//               const SizedBox(height: 24),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: summary.items.length,
//                   itemBuilder: (context, i) {
//                     final item = summary.items[i];
//                     return ListTile(
//                       title: Text(item.product.name),
//                       subtitle: Text('Cantidad: ${item.quantity}'),
//                       trailing: Text(currency.format(item.subtotal)),
//                     );
//                   },
//                 ),
//               ),
//               const Divider(),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     'Total:',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   Text(
//                     currency.format(summary.total),
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Text('Fecha: ${dateFormatter.format(summary.createdAt)}'),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 icon: const Icon(Icons.home),
//                 label: const Text('Volver al inicio'),
//                 onPressed: () {
//                   _reloadProducts(context);
//                   Navigator.popUntil(context, (r) => r.isFirst);
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:inventory_onffline_first/domain/entities/checkout_summary_item_entity.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/product/product_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';

class PaymentSuccessPage extends StatelessWidget {
  final CheckoutSummary summary;

  const PaymentSuccessPage({super.key, required this.summary});

  void _reloadProducts(BuildContext context) {
    context.read<ProductBloc>().add(LoadProductsEvent());
  }

  Future<void> _generateAndDownloadReceipt(BuildContext context) async {
    final pdf = pw.Document();
    final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    // Obtener vendedor y ubicación
    final authState = context.read<AuthBloc>().state;
    String sellerName = 'Desconocido';
    String storeOrWarehouse = '-';

    if (authState is AuthAuthenticated) {
      sellerName = authState.user.username;
    }

    final storeState = context.read<StoreBloc>().state;
    final warehouseState = context.read<WarehouseBloc>().state;
    final firstProduct = summary.items.isNotEmpty ? summary.items.first.product : null;

    if (firstProduct != null) {
      if (firstProduct.storeId != null && storeState is StoreLoaded) {
        final store = storeState.stores.firstWhere(
          (s) => s.id == firstProduct.storeId,
          orElse: () => StoreEntity(id: 0, name: 'Tienda desconocida', location: ''),
        );
        storeOrWarehouse = 'Tienda: ${store.name}';
      } else if (firstProduct.warehouseId != null && warehouseState is WarehouseLoaded) {
        final warehouse = warehouseState.warehouses.firstWhere(
          (w) => w.id == firstProduct.warehouseId,
          orElse: () => WarehouseEntity(id: 0, name: 'Almacén desconocido', location: ''),
        );
        storeOrWarehouse = 'Almacén: ${warehouse.name}';
      }
    }

    // Crear PDF
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'RECIBO DE VENTA',
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 8),
                pw.Text('Vendedor: $sellerName'),
                pw.Text(storeOrWarehouse),
                pw.Text('Fecha: ${dateFormatter.format(summary.createdAt)}'),
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Producto', 'Cantidad', 'Precio', 'Subtotal'],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  data: summary.items
                      .map((item) => [
                            item.product.name,
                            '${item.quantity}',
                            currency.format(item.product.price),
                            currency.format(item.subtotal),
                          ])
                      .toList(),
                ),
                pw.Divider(),
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(
                    'Total: ${currency.format(summary.total)}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Gracias por su compra.',
                  style: pw.TextStyle(fontSize: 14),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'recibo_${summary.createdAt.millisecondsSinceEpoch}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _reloadProducts(context);
          Navigator.pop(context);
        } else {
          _reloadProducts(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Venta completada'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              _reloadProducts(context);
              Navigator.pop(context);
            },
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔹 Animación Lottie en lugar del ícono
              SizedBox(
                height: 160,
                width: 160,
                child: Lottie.asset(
                  'assets/animations/success.json',
                  repeat: false,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '¡Venta registrada correctamente!',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // 🔹 Lista de productos vendidos
              Expanded(
                child: ListView.builder(
                  itemCount: summary.items.length,
                  itemBuilder: (context, i) {
                    final item = summary.items[i];
                    return ListTile(
                      title: Text(item.product.name),
                      subtitle: Text('Cantidad: ${item.quantity}'),
                      trailing: Text(currency.format(item.subtotal)),
                    );
                  },
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    currency.format(summary.total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('Fecha: ${dateFormatter.format(summary.createdAt)}'),
              const SizedBox(height: 20),

              // 🔹 Botón descargar recibo
              ElevatedButton.icon(
                icon: const Icon(Icons.download, color: Colors.white),
                label: const Text('Descargar recibo', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () => _generateAndDownloadReceipt(context),
              ),
              const SizedBox(height: 12),

              // 🔹 Botón volver al inicio
              ElevatedButton.icon(
                icon: const Icon(Icons.home, color: Colors.white),
                label: const Text('Volver al inicio', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  _reloadProducts(context);
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}


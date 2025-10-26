// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:inventory_onffline_first/features/pages/sales/payment_success_page.dart';
// import 'package:uuid/uuid.dart';
// import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/sale_entity.dart';
// import 'package:inventory_onffline_first/features/bloc/sale/sale_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';

// class SalePage extends StatefulWidget {
//   final ProductEntity product;

//   const SalePage({super.key, required this.product});

//   @override
//   State<SalePage> createState() => _SalePageState();
// }

// class _SalePageState extends State<SalePage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _quantityController = TextEditingController();

//   double total = 0.0;
//   int availableStock = 0;
//   String? authorId;
//   int? storeId;

//   @override
//   void initState() {
//     super.initState();
//     _quantityController.addListener(_calculateTotal);

//     final authState = context.read<AuthBloc>().state;
//     if (authState is AuthAuthenticated) {
//       authorId = authState.user.id;
//       storeId = authState.user.storeId;
//     }

//     // Definir stock actual del producto
//     availableStock = widget.product.quantity ?? 0;
//   }

//   void _calculateTotal() {
//     final qty = int.tryParse(_quantityController.text) ?? 0;
//     setState(() {
//       total = widget.product.price * qty;
//     });
//   }

//   void _createSale(BuildContext context) {
//     if (!_formKey.currentState!.validate()) return;

//     final qty = int.parse(_quantityController.text);
//     if (qty > availableStock) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Cantidad supera el stock disponible.'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//       return;
//     }

//     final sale = SaleEntity(
//       id: const Uuid().v4(),
//       productId: widget.product.id!,
//       productName: widget.product.name,
//       quantity: qty,
//       price: widget.product.price,
//       total: total,
//       authorId: authorId ?? 'unknown',
//       storeId: storeId,
//       createdAt: DateTime.now(),
//       synced: false,
//     );

//     context.read<SaleBloc>().add(CreateSaleEvent(sale));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);

//     return Scaffold(
//       appBar: AppBar(title: const Text('Venta de Producto')),
//       body: BlocConsumer<SaleBloc, SaleState>(
//         listener: (context, state) {
//           if (state is SaleSuccess) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => PaymentSuccessPage(
//                   sale: state
//                       .sale, // Asegúrate de incluir `sale` en el estado SaleSuccess
//                 ),
//               ),
//             );
//           } else if (state is SaleError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(state.message),
//                 backgroundColor: Colors.redAccent,
//               ),
//             );
//           }
//         },
//         builder: (context, state) {
//           if (state is SaleLoading) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Form(
//               key: _formKey,
//               child: ListView(
//                 children: [
//                   // 🔹 Información del producto
//                   Card(
//                     elevation: 2,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             widget.product.name,
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'Precio: ${currency.format(widget.product.price)}',
//                           ),
//                           Text('Stock disponible: $availableStock'),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // 🔹 Ingreso de cantidad
//                   TextFormField(
//                     controller: _quantityController,
//                     decoration: const InputDecoration(
//                       labelText: 'Cantidad a vender',
//                       border: OutlineInputBorder(),
//                     ),
//                     keyboardType: TextInputType.number,
//                     validator: (val) {
//                       if (val == null || val.isEmpty)
//                         return 'Ingrese una cantidad';
//                       final qty = int.tryParse(val);
//                       if (qty == null || qty <= 0) return 'Cantidad inválida';
//                       if (qty > availableStock)
//                         return 'No hay suficiente stock';
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 24),

//                   // 🔹 Total
//                   Center(
//                     child: Text(
//                       'Total: ${currency.format(total)}',
//                       style: const TextStyle(
//                         fontSize: 24,
//                         color: Colors.indigo,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 30),

//                   // 🔹 Botón de acción
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.payment),
//                     label: const Text('Proceder al pago'),
//                     style: ElevatedButton.styleFrom(
//                       minimumSize: const Size(double.infinity, 50),
//                     ),
//                     onPressed: () => _createSale(context),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _quantityController.dispose();
//     super.dispose();
//   }
// }

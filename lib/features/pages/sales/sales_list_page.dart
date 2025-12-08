import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/features/bloc/sale/sale_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/user/user_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:pdf/pdf.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SaleListPage extends StatefulWidget {
  const SaleListPage({super.key});

  @override
  State<SaleListPage> createState() => _SaleListPageState();
}

class _SaleListPageState extends State<SaleListPage> {
  UserEntity? currentUser;
  String selectedOrigin = 'global';
  int? selectedStoreId;
  int? selectedWarehouseId;
  bool isGenerating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        currentUser = authState.user;
        final role = currentUser?.role.toLowerCase();
        context.read<SaleBloc>().add(
          LoadSalesEvent(
            storeId: currentUser?.storeId,
            warehouseId: currentUser?.warehouseId,
            authorId: role == 'administrador' || role == 'gerente'
                ? null
                : currentUser?.id,
          ),
        );
      }
      // 🔹 Si es admin, cargar tiendas y almacenes
      if (currentUser?.role.toLowerCase() == 'administrador') {
        context.read<StoreBloc>().add(LoadStores());
        context.read<WarehouseBloc>().add(LoadWarehouses());
      }
      context.read<UserBloc>().add(LoadUsersEvent());
    });
  }

  void _applyFilter() {
    int? storeId;
    int? warehouseId;

    if (selectedOrigin == 'store') storeId = selectedStoreId;
    if (selectedOrigin == 'warehouse') warehouseId = selectedWarehouseId;

    context.read<SaleBloc>().add(
      LoadSalesEvent(storeId: storeId, warehouseId: warehouseId),
    );
  }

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

  String _resolveUserName(String? userId, List<UserEntity> users) {
    if (userId == null) return '-';
    return users
        .firstWhere(
          (u) => u.id == userId,
          orElse: () => UserEntity(
            id: '0',
            username: 'Desconocido',
            email: '',
            password: '',
            role: '',
          ),
        )
        .username;
  }

  Future<void> _generatePdfReport() async {
    setState(() => isGenerating = true);

    try {
      final saleState = context.read<SaleBloc>().state;
      if (saleState is! SaleLoaded) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay datos de ventas para generar el reporte.'),
            ),
          );
        }
        return;
      }

      final storeState = context.read<StoreBloc>().state;
      final warehouseState = context.read<WarehouseBloc>().state;
      final userState = context.read<UserBloc>().state;

      final stores = storeState is StoreLoaded
          ? storeState.stores
          : <StoreEntity>[];
      final warehouses = warehouseState is WarehouseLoaded
          ? warehouseState.warehouses
          : <WarehouseEntity>[];
      final users = userState is UserLoaded ? userState.users : <UserEntity>[];

      final sales = saleState.sales;

      // Formatters
      final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
      final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
      final headerDateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

      // Build PDF document
      final pdf = pw.Document();

      // Table headers
      final headers = [
        'ID',
        'Producto',
        'Cantidad',
        'Precio unit.',
        'Total',
        'Vendedor',
        'Ubicación',
        'Origen',
        'Fecha',
        'CI/NIT',
        'Cliente',
      ];

      // Table rows
      final data = sales.map((sale) {
        final sellerName = currentUser?.id == sale.authorId
            ? 'Tu'
            : _resolveUserName(sale.authorId, users);
        final isStore = sale.storeId != null;
        final locationName = isStore
            ? _resolveStoreName(sale.storeId, stores)
            : _resolveWarehouseName(sale.warehouseId, warehouses);
        final origin = isStore ? 'Tienda' : 'Almacén';

        return [
          sale.id?.toString() ?? '',
          sale.productName ?? '',
          sale.quantity?.toString() ?? sale.quantity.toString(),
          (sale.price != null) ? currency.format(sale.price) : '',
          (sale.total != null)
              ? currency.format(sale.total)
              : currency.format(0),
          sellerName,
          locationName,
          origin,
          dateFormatter.format(sale.createdAt),
          sale.customerId ?? '',
          sale.customerName ?? '',
        ];
      }).toList();

      // Calculate totals
      final totalAmount = sales.fold<double>(
        0.0,
        (acc, s) => acc + (s.total ?? 0.0),
      );
      final totalCount = sales.fold<int>(
        0,
        (acc, s) => acc + (s.quantity ?? 0),
      );

      // Add pages to PDF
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
                        'Reporte de Ventas',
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
                      pw.Text('Total ventas: ${currency.format(totalAmount)}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 8),
              // Table
              pw.TableHelper.fromTextArray(
                headers: headers,
                data: data,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellAlignment: pw.Alignment.centerLeft,
                columnWidths: {
                  0: const pw.FixedColumnWidth(28), // ID
                  1: const pw.FlexColumnWidth(3), // product
                  2: const pw.FixedColumnWidth(42), // qty
                  3: const pw.FixedColumnWidth(60), // unit price
                  4: const pw.FixedColumnWidth(60), // total
                  5: const pw.FlexColumnWidth(2),
                  6: const pw.FlexColumnWidth(2),
                  7: const pw.FixedColumnWidth(50),
                  8: const pw.FixedColumnWidth(70),
                  8: const pw.FixedColumnWidth(30),
                  8: const pw.FixedColumnWidth(40),
                },
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellHeight: 20,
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
                    'Número de registros: $totalCount',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                  pw.Text(
                    'Total: ${currency.format(totalAmount)}',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ];
          },
        ),
      );

      // Save document to bytes and share using printing
      final bytes = await pdf.save();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'reporte_ventas_$timestamp.pdf';

      // Use Printing.sharePdf to show platform share sheet
      await Printing.sharePdf(bytes: bytes, filename: filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reporte PDF generado y compartido: $filename'),
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Error generating PDF report: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al generar el PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return const SizedBox();

    final user = authState.user;
    final role = user.role.toLowerCase();

    final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Ventas')),
      body: Column(
        children: [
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
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Origen de ventas',
                              border: OutlineInputBorder(),
                            ),
                            value: selectedOrigin,
                            items: const [
                              DropdownMenuItem(
                                value: 'global',
                                child: Text('Global (todas)'),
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
                              value: selectedWarehouseId,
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
          Expanded(
            child: BlocBuilder<SaleBloc, SaleState>(
              builder: (context, state) {
                if (state is SaleLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is SaleLoaded) {
                  final sales = state.sales;
                  if (sales.isEmpty) {
                    return const Center(
                      child: Text('No hay ventas registradas.'),
                    );
                  }

                  final storeState = context.read<StoreBloc>().state;
                  final warehouseState = context.read<WarehouseBloc>().state;
                  final userState = context.read<UserBloc>().state;
                  final stores = storeState is StoreLoaded
                      ? storeState.stores
                      : <StoreEntity>[];
                  final warehouses = warehouseState is WarehouseLoaded
                      ? warehouseState.warehouses
                      : <WarehouseEntity>[];
                  final users = userState is UserLoaded
                      ? userState.users
                      : <UserEntity>[];

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: sales.length,
                    itemBuilder: (_, i) {
                      final sale = sales[i];
                      final sellerName = currentUser?.id == sale.authorId
                          ? 'Tu'
                          : _resolveUserName(sale.authorId, users);
                      final locationName = sale.storeId != null
                          ? _resolveStoreName(sale.storeId, stores)
                          : _resolveWarehouseName(sale.warehouseId, warehouses);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            sale.productName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Cantidad: ${sale.quantity} | Total: ${currency.format(sale.total)}\n'
                            'Vendedor: $sellerName | Ubicación: $locationName\n'
                            '${dateFormatter.format(sale.createdAt)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is SaleError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isGenerating ? null : _generatePdfReport,
        label: isGenerating
            ? const Text('Generando...')
            : const Text('Generar PDF'),
        icon: isGenerating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.picture_as_pdf),
      ),
    );
  }
}

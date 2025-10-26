import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:inventory_onffline_first/domain/entities/transfer_entity.dart';
import 'package:inventory_onffline_first/domain/entities/product_entity.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/transfer/transfer_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';

class TransferPage extends StatefulWidget {
  final ProductEntity product;
  const TransferPage({super.key, required this.product});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();

  String toType = 'store';
  int? toId;
  late int availableQuantity;

  @override
  void initState() {
    super.initState();
    availableQuantity = widget.product.quantity;
    context.read<StoreBloc>().add(LoadStores());
    context.read<WarehouseBloc>().add(LoadWarehouses());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _submitTransfer(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final qty = int.parse(_quantityController.text);

    final transfer = TransferEntity(
      id: const Uuid().v4(),
      productId: widget.product.id!,
      productName: widget.product.name,
      quantity: qty,
      fromLocationType: widget.product.storeId != null ? 'store' : 'warehouse',
      fromLocationId: widget.product.storeId ?? widget.product.warehouseId!,
      toLocationType: toType,
      toLocationId: toId!,
      authorId: 'admin', // 🔸 reemplazar por usuario actual autenticado
      createdAt: DateTime.now(),
    );

    context.read<TransferBloc>().add(CreateTransferEvent(transfer));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transferir Producto')),
      body: BlocConsumer<TransferBloc, TransferState>(
        listener: (context, state) {
          if (state is TransferCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Transferencia creada con éxito'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is TransferError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('⚠️ ${state.message}'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TransferLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return MultiBlocBuilder<
            StoreBloc,
            StoreState,
            WarehouseBloc,
            WarehouseState
          >(
            blocs: [context.read<StoreBloc>(), context.read<WarehouseBloc>()],
            builder: (context, storeState, warehouseState) {
              final stores = storeState is StoreLoaded
                  ? storeState.stores
                  : <StoreEntity>[];
              final warehouses = warehouseState is WarehouseLoaded
                  ? warehouseState.warehouses
                  : <WarehouseEntity>[];

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      // 🔹 Información del producto
                      Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          title: Text(
                            widget.product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Text(
                            'Categoría: ${widget.product.category}\n'
                            'Ubicación: ${widget.product.storeId != null ? "Tienda #${widget.product.storeId}" : "Almacén #${widget.product.warehouseId}"}\n'
                            'Stock disponible: $availableQuantity',
                          ),
                          leading: (widget.product.imageUrl.isNotEmpty)
                              ? CachedNetworkImage(
                                  imageUrl: widget.product.imageUrl,
                                  placeholder: (_, __) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (_, __, ___) =>
                                      const Icon(Icons.image_not_supported),
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.inventory_2, size: 48),
                        ),
                      ),

                      // 🔹 Cantidad
                      TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad a transferir',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Ingrese una cantidad';
                          }
                          final qty = int.tryParse(v);
                          if (qty == null || qty <= 0) {
                            return 'Cantidad inválida';
                          }
                          if (qty > availableQuantity) {
                            return 'No hay suficiente stock (máx. $availableQuantity)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // 🔹 Tipo de destino
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Transferir a',
                          border: OutlineInputBorder(),
                        ),
                        value: toType,
                        items: const [
                          DropdownMenuItem(
                            value: 'store',
                            child: Text('Tienda'),
                          ),
                          DropdownMenuItem(
                            value: 'warehouse',
                            child: Text('Almacén'),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() {
                            toType = val!;
                            toId = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // 🔹 Selección de destino
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: toType == 'store'
                              ? 'Seleccionar tienda destino'
                              : 'Seleccionar almacén destino',
                          border: const OutlineInputBorder(),
                        ),
                        initialValue: toId,
                        items: toType == 'store'
                            ? stores
                                  .map(
                                    (StoreEntity loc) => DropdownMenuItem<int>(
                                      value: loc.id!,
                                      child: Text(loc.name),
                                    ),
                                  )
                                  .toList()
                            : warehouses
                                  .map(
                                    (WarehouseEntity loc) =>
                                        DropdownMenuItem<int>(
                                          value: loc.id!,
                                          child: Text(
                                            '${loc.name} (${loc.location})',
                                          ),
                                        ),
                                  )
                                  .toList(),
                        onChanged: (val) => setState(() => toId = val),
                        validator: (v) => v == null
                            ? 'Seleccione una ${toType == 'store' ? 'tienda' : 'almacén'}'
                            : null,
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton.icon(
                        onPressed: () => _submitTransfer(context),
                        icon: const Icon(Icons.compare_arrows),
                        label: const Text('Transferir'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 🔹 Helper para combinar múltiples blocs en el builder
class MultiBlocBuilder<
  B1 extends StateStreamable<S1>,
  S1,
  B2 extends StateStreamable<S2>,
  S2
>
    extends StatelessWidget {
  final List<StateStreamable> blocs;
  final Widget Function(BuildContext, S1, S2) builder;

  const MultiBlocBuilder({
    super.key,
    required this.blocs,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B1, S1>(
      bloc: blocs[0] as B1,
      builder: (context, state1) {
        return BlocBuilder<B2, S2>(
          bloc: blocs[1] as B2,
          builder: (context, state2) {
            return builder(context, state1, state2);
          },
        );
      },
    );
  }
}

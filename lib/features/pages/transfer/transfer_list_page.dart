import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
import 'package:inventory_onffline_first/features/bloc/transfer/transfer_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';

class TransferListPage extends StatefulWidget {
  const TransferListPage({super.key});

  @override
  State<TransferListPage> createState() => _TransferListPageState();
}

class _TransferListPageState extends State<TransferListPage> {
  UserEntity? currentUser;
  String selectedScope = 'global';
  int? selectedStoreId;
  int? selectedWarehouseId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        currentUser = authState.user;
        context.read<TransferBloc>().add(
          LoadTransfersEvent(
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
    });
  }

  void _reloadTransfers() {
    context.read<TransferBloc>().add(
      LoadTransfersEvent(
        storeId: selectedScope == 'store' ? selectedStoreId : null,
        warehouseId: selectedScope == 'warehouse' ? selectedWarehouseId : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    currentUser = authState is AuthAuthenticated ? authState.user : null;
    final role = currentUser?.role.toLowerCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Transferencias')),
      body: Column(
        children: [
          if (role == 'administrador')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                            value: selectedScope,
                            decoration: const InputDecoration(
                              labelText: 'Mostrar transferencias de:',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'global',
                                child: Text('Global'),
                              ),
                              DropdownMenuItem(
                                value: 'store',
                                child: Text('Tienda'),
                              ),
                              DropdownMenuItem(
                                value: 'warehouse',
                                child: Text('Almacén'),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() {
                                selectedScope = v!;
                                selectedStoreId = null;
                                selectedWarehouseId = null;
                              });
                              _reloadTransfers();
                            },
                          ),
                          const SizedBox(height: 10),
                          if (selectedScope == 'store')
                            DropdownButtonFormField<int>(
                              value: selectedStoreId,
                              decoration: const InputDecoration(
                                labelText: 'Seleccionar tienda',
                                border: OutlineInputBorder(),
                              ),
                              items: stores
                                  .map(
                                    (s) => DropdownMenuItem<int>(
                                      value: s.id,
                                      child: Text(s.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() => selectedStoreId = v);
                                _reloadTransfers();
                              },
                            ),
                          if (selectedScope == 'warehouse')
                            DropdownButtonFormField<int>(
                              value: selectedWarehouseId,
                              decoration: const InputDecoration(
                                labelText: 'Seleccionar almacén',
                                border: OutlineInputBorder(),
                              ),
                              items: warehouses
                                  .map(
                                    (w) => DropdownMenuItem<int>(
                                      value: w.id,
                                      child: Text(w.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() => selectedWarehouseId = v);
                                _reloadTransfers();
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
            child: BlocBuilder<TransferBloc, TransferState>(
              builder: (context, state) {
                if (state is TransferLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TransferLoaded) {
                  if (state.transfers.isEmpty) {
                    return const Center(
                      child: Text('No hay transferencias registradas.'),
                    );
                  }
                  return ListView.builder(
                    itemCount: state.transfers.length,
                    itemBuilder: (_, i) {
                      final t = state.transfers[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text('Producto ID: ${t.productId}'),
                          subtitle: Text(
                            '${t.quantity} unidades\n${t.fromLocationType} → ${t.toLocationType}\n${t.createdAt}',
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is TransferError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

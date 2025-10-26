// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:inventory_onffline_first/domain/entities/user.dart';
// import 'package:inventory_onffline_first/features/bloc/sale/sale_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/auth/auth_state.dart';
// import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
// import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
// import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
// import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';

// class SaleListPage extends StatefulWidget {
//   const SaleListPage({super.key});

//   @override
//   State<SaleListPage> createState() => _SaleListPageState();
// }

// class _SaleListPageState extends State<SaleListPage> {
//   UserEntity? currentUser;
//   String selectedOrigin = 'global';
//   int? selectedStoreId;
//   int? selectedWarehouseId;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final authState = context.read<AuthBloc>().state;
//       if (authState is AuthAuthenticated) {
//         currentUser = authState.user;
//         final role = currentUser?.role.toLowerCase();
//         context.read<SaleBloc>().add(
//           LoadSalesEvent(
//             storeId: currentUser?.storeId,
//             warehouseId: currentUser?.warehouseId,
//             authorId: role == 'administrador' || role == 'gerente'
//                 ? null
//                 : currentUser?.id,
//           ),
//         );
//       }
//       // 🔹 Si es admin, cargar tiendas y almacenes
//       if (currentUser?.role.toLowerCase() == 'administrador') {
//         context.read<StoreBloc>().add(LoadStores());
//         context.read<WarehouseBloc>().add(LoadWarehouses());
//       }
//     });
//   }

//   void _applyFilter() {
//     int? storeId;
//     int? warehouseId;

//     if (selectedOrigin == 'store') storeId = selectedStoreId;
//     if (selectedOrigin == 'warehouse') warehouseId = selectedWarehouseId;

//     context.read<SaleBloc>().add(
//       LoadSalesEvent(storeId: storeId, warehouseId: warehouseId),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authState = context.watch<AuthBloc>().state;
//     if (authState is! AuthAuthenticated) return const SizedBox();

//     final user = authState.user;
//     final role = user.role.toLowerCase();

//     final currency = NumberFormat.currency(symbol: 'Bs ', decimalDigits: 2);
//     final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

//     return Scaffold(
//       appBar: AppBar(title: const Text('Historial de Ventas')),
//       body: Column(
//         children: [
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
//                         children: [
//                           DropdownButtonFormField<String>(
//                             decoration: const InputDecoration(
//                               labelText: 'Origen de ventas',
//                               border: OutlineInputBorder(),
//                             ),
//                             value: selectedOrigin,
//                             items: const [
//                               DropdownMenuItem(
//                                 value: 'global',
//                                 child: Text('Global (todas)'),
//                               ),
//                               DropdownMenuItem(
//                                 value: 'store',
//                                 child: Text('Tienda'),
//                               ),
//                               DropdownMenuItem(
//                                 value: 'warehouse',
//                                 child: Text('Almacén'),
//                               ),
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
//                               value: selectedStoreId,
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
//                               value: selectedWarehouseId,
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
//           Expanded(
//             child: BlocBuilder<SaleBloc, SaleState>(
//               builder: (context, state) {
//                 if (state is SaleLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (state is SaleLoaded) {
//                   final sales = state.sales;
//                   if (sales.isEmpty) {
//                     return const Center(
//                       child: Text('No hay ventas registradas.'),
//                     );
//                   }
//                   return ListView.builder(
//                     padding: const EdgeInsets.all(8),
//                     itemCount: sales.length,
//                     itemBuilder: (_, i) {
//                       final sale = sales[i];
//                       return Card(
//                         elevation: 2,
//                         margin: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         child: ListTile(
//                           title: Text(
//                             sale.productName,
//                             style: const TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                           subtitle: Text(
//                             'Cantidad: ${sale.quantity}  |  Total: ${currency.format(sale.total)}\n'
//                             'Autor: ${sale.authorId}  |  ${dateFormatter.format(sale.createdAt)}',
//                             style: const TextStyle(
//                               fontSize: 13,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 } else if (state is SaleError) {
//                   return Center(child: Text('Error: ${state.message}'));
//                 }
//                 return const SizedBox.shrink();
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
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

  // Cache local para nombres de usuarios
  final Map<String, String> _userNameCache = {};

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
                              DropdownMenuItem(
                                value: 'warehouse',
                                child: Text('Almacén'),
                              ),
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
                              value: selectedStoreId,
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
    );
  }
}

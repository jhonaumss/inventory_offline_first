import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';
import 'package:inventory_onffline_first/features/pages/warehouse/warehouse_form_page.dart';
import 'package:inventory_onffline_first/features/widgets/confirmation_dialog.dart';

class WarehouseListPage extends StatefulWidget {
  const WarehouseListPage({super.key});

  @override
  State<WarehouseListPage> createState() => _WarehouseListPageState();
}

class _WarehouseListPageState extends State<WarehouseListPage> {
  @override
  void initState() {
    super.initState();
    context.read<WarehouseBloc>().add(LoadWarehouses());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Almacenes')),
      body: BlocBuilder<WarehouseBloc, WarehouseState>(
        builder: (context, state) {
          if (state is WarehouseLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is WarehouseLoaded) {
            if (state.warehouses.isEmpty) {
              return const Center(child: Text('No hay almacenes registrados.'));
            }

            return ListView.builder(
              itemCount: state.warehouses.length,
              itemBuilder: (_, i) {
                final warehouse = state.warehouses[i];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(warehouse.name),
                    subtitle: Text(
                      '${warehouse.location}\nTel: ${warehouse.phone}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.indigo),
                          onPressed: () {
                            Navigator.push(
                              context,
                              _slideTransition(
                                WarehouseFormPage(warehouse: warehouse),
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
                            final confirm = await showConfirmationDialog(
                              context,
                              'Eliminar almacén',
                              '¿Deseas eliminar el almacén "${warehouse.name}"?',
                            );
                            if (confirm == true) {
                              context.read<WarehouseBloc>().add(
                                DeleteWarehouseEvent(warehouse.id!),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is WarehouseError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, _slideTransition(const WarehouseFormPage()));
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }

  /// Animación de transición tipo slide
  Route _slideTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: Curves.ease));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}

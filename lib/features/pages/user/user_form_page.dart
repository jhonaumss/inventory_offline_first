import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/user.dart';
import 'package:inventory_onffline_first/domain/entities/store_entity.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/user/user_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/store/store_bloc.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';

class UserFormPage extends StatefulWidget {
  final UserEntity? user;
  const UserFormPage({super.key, this.user});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController usernameCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController passwordCtrl;
  String? selectedRole;
  String? locationType; // “store” o “warehouse”
  int? selectedLocationId;

  final List<String> roles = ['administrador', 'gerente', 'vendedor'];

  @override
  void initState() {
    super.initState();
    usernameCtrl = TextEditingController(text: widget.user?.username ?? '');
    emailCtrl = TextEditingController(text: widget.user?.email ?? '');
    passwordCtrl = TextEditingController();
    selectedRole = widget.user?.role ?? 'vendedor';
    locationType = 'store';

    // Si el usuario tiene tienda o almacén asignado, detectar el tipo
    if (widget.user?.storeId != null) {
      locationType = 'store';
      selectedLocationId = widget.user?.storeId;
    } else if (widget.user?.warehouseId != null) {
      locationType = 'warehouse';
      selectedLocationId = widget.user?.warehouseId;
    }

    // Cargar tiendas y almacenes
    context.read<StoreBloc>().add(LoadStores());
    context.read<WarehouseBloc>().add(LoadWarehouses());
  }

  void _saveUser(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final isEditing = widget.user != null;

    final user = UserEntity(
      id: widget.user?.id,
      username: usernameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      password: passwordCtrl.text.trim(),
      role: selectedRole!,
      storeId: (locationType == 'store') ? selectedLocationId : null,
      warehouseId: (locationType == 'warehouse') ? selectedLocationId : null,
    );

    if (isEditing) {
      context.read<UserBloc>().add(UpdateUserEvent(user));
    } else {
      context.read<UserBloc>().add(AddUserEvent(user));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.user != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: BlocBuilder<StoreBloc, StoreState>(
        builder: (context, storeState) {
          return BlocBuilder<WarehouseBloc, WarehouseState>(
            builder: (context, warehouseState) {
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
                      TextFormField(
                        controller: usernameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre de usuario',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Campo obligatorio' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Campo obligatorio' : null,
                      ),
                      const SizedBox(height: 12),
                      if (!isEditing)
                        TextFormField(
                          controller: passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Contraseña',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Campo obligatorio'
                              : null,
                        ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Rol',
                          border: OutlineInputBorder(),
                        ),
                        initialValue: selectedRole,
                        items: roles
                            .map(
                              (r) => DropdownMenuItem(value: r, child: Text(r)),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedRole = value;
                            locationType = 'store';
                            selectedLocationId = null;
                          });
                        },
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Seleccione un rol' : null,
                      ),
                      const SizedBox(height: 16),

                      // 🔹 Mostrar selección de tipo de ubicación solo si gerente o vendedor
                      if (selectedRole == 'gerente' ||
                          selectedRole == 'vendedor') ...[
                        // DropdownButtonFormField<String>(
                        //   decoration: const InputDecoration(
                        //     labelText: 'Tipo de ubicación',
                        //     border: OutlineInputBorder(),
                        //   ),
                        //   initialValue: locationType,
                        //   items: const [
                        //     DropdownMenuItem(
                        //       value: 'store',
                        //       child: Text('Tienda'),
                        //     ),
                        //     DropdownMenuItem(
                        //       value: 'warehouse',
                        //       child: Text('Almacén'),
                        //     ),
                        //   ],
                        //   onChanged: (value) {
                        //     setState(() {
                        //       locationType = value;
                        //       selectedLocationId = null;
                        //     });
                        //   },
                        //   validator: (v) =>
                        //       v == null ? 'Seleccione tipo de ubicación' : null,
                        // ),
                        const SizedBox(height: 12),

                        if (locationType == 'store')
                          DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: 'Seleccionar tienda',
                              border: OutlineInputBorder(),
                            ),
                            initialValue: selectedLocationId,
                            items: stores.map((store) {
                              return DropdownMenuItem<int>(
                                value: store.id,
                                child: Text(store.name),
                              );
                            }).toList(),
                            onChanged: (value) =>
                                setState(() => selectedLocationId = value),
                            validator: (v) =>
                                v == null ? 'Seleccione una tienda' : null,
                          ),
                        if (locationType == 'warehouse')
                          DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: 'Seleccionar almacén',
                              border: OutlineInputBorder(),
                            ),
                            initialValue: selectedLocationId,
                            items: warehouses.map((w) {
                              return DropdownMenuItem<int>(
                                value: w.id,
                                child: Text('${w.name} (${w.location})'),
                              );
                            }).toList(),
                            onChanged: (value) =>
                                setState(() => selectedLocationId = value),
                            validator: (v) =>
                                v == null ? 'Seleccione un almacén' : null,
                          ),
                      ],

                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: Icon(isEditing ? Icons.save : Icons.add),
                        label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () => _saveUser(context),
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

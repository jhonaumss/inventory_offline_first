import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_onffline_first/domain/entities/warehouse_entity.dart';
import 'package:inventory_onffline_first/features/bloc/warehouse/warehouse_bloc.dart';

class WarehouseFormPage extends StatefulWidget {
  final WarehouseEntity? warehouse;
  const WarehouseFormPage({super.key, this.warehouse});

  @override
  State<WarehouseFormPage> createState() => _WarehouseFormPageState();
}

class _WarehouseFormPageState extends State<WarehouseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameCtrl;
  late TextEditingController locationCtrl;
  late TextEditingController phoneCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.warehouse?.name ?? '');
    locationCtrl = TextEditingController(
      text: widget.warehouse?.location ?? '',
    );
    phoneCtrl = TextEditingController(text: widget.warehouse?.phone ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.warehouse != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar almacén' : 'Nuevo almacén'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: 'Ubicación'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              TextFormField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final warehouse = WarehouseEntity(
                      id: widget.warehouse?.id,
                      name: nameCtrl.text,
                      location: locationCtrl.text,
                      phone: phoneCtrl.text,
                      createdAt: widget.warehouse?.createdAt ?? DateTime.now(),
                    );

                    if (isEditing) {
                      context.read<WarehouseBloc>().add(
                        UpdateWarehouseEvent(warehouse),
                      );
                    } else {
                      context.read<WarehouseBloc>().add(
                        AddWarehouseEvent(warehouse),
                      );
                    }

                    Navigator.pop(context);
                  }
                },
                child: Text(isEditing ? 'Actualizar' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
